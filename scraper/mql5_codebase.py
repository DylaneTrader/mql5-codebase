"""Scraper incrémental de la MQL5 Code Base (MetaTrader 5 : Experts et Indicateurs).

Pour chaque code publié, il crée un dossier <Catégorie>/<id>-<slug>/ contenant :
  - les fichiers sources (.mq5, et .mqh par défaut, nécessaires à la compilation)
  - README.md : titre, auteur, dates, lien et description complète
  - meta.json : métadonnées brutes

L'état est conservé dans data/state.json : une relance ne traite que les nouveaux codes.

Usage :
  python scraper/mql5_codebase.py                       # run normal (incrémental)
  python scraper/mql5_codebase.py --max-new 50          # limite le nombre de nouveaux codes
  python scraper/mql5_codebase.py --categories experts  # une seule catégorie
"""

from __future__ import annotations

import argparse
import json
import random
import re
import sys
import time
import unicodedata
from datetime import datetime, timezone
from pathlib import Path

import requests
from bs4 import BeautifulSoup

try:
    from markdownify import markdownify as html_to_md
except ImportError:  # repli : texte brut
    html_to_md = None

BASE = "https://www.mql5.com"
ROOT = Path(__file__).resolve().parent.parent
STATE_FILE = ROOT / "data" / "state.json"

CATEGORIES = {
    "experts": "Experts",
    "indicators": "Indicators",
}

HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
        "(KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36"
    ),
    "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
    "Accept-Language": "en-US,en;q=0.9",
}


class Blocked(Exception):
    """mql5.com refuse nos requêtes (403/429 ou connexions coupées) : il faut arrêter le run."""


class Client:
    def __init__(self, delay: float):
        self.session = requests.Session()
        self.session.headers.update(HEADERS)
        self.delay = delay
        self._last = 0.0

    def get(self, url: str, retries: int = 3) -> requests.Response:
        for attempt in range(1, retries + 1):
            # pause avec gigue pour ne pas déclencher l'anti-bot
            wait = self.delay * random.uniform(1.0, 1.6) - (time.monotonic() - self._last)
            if wait > 0:
                time.sleep(wait)
            self._last = time.monotonic()
            try:
                r = self.session.get(url, timeout=30)
            except requests.ConnectionError:
                # l'anti-bot coupe aussi la connexion sans réponse
                if attempt == retries:
                    raise Blocked(f"connexion refusée : {url}")
                time.sleep(30 * attempt)
                continue
            except requests.Timeout:
                if attempt == retries:
                    raise
                time.sleep(15 * attempt)
                continue
            if r.status_code == 200:
                return r
            if r.status_code in (403, 429):
                raise Blocked(f"HTTP {r.status_code} : {url}")
            if r.status_code in (500, 502, 503, 504) and attempt < retries:
                time.sleep(15 * attempt)
                continue
            r.raise_for_status()
        raise RuntimeError(f"Échec après {retries} tentatives : {url}")


# --------------------------------------------------------------------------- état

def load_state() -> dict:
    if STATE_FILE.exists():
        return json.loads(STATE_FILE.read_text(encoding="utf-8"))
    return {"codes": {}, "backfill_complete": {}}


def save_state(state: dict) -> None:
    STATE_FILE.parent.mkdir(parents=True, exist_ok=True)
    tmp = STATE_FILE.with_suffix(".tmp")
    tmp.write_text(json.dumps(state, indent=1, ensure_ascii=False, sort_keys=True), encoding="utf-8")
    tmp.replace(STATE_FILE)


# --------------------------------------------------------------------------- listing

def parse_listing(html: str) -> list[tuple[str, str]]:
    """Renvoie [(id, titre)] des tuiles de la page de liste, dans l'ordre."""
    soup = BeautifulSoup(html, "html.parser")
    items = []
    for tile in soup.select("div.code-tile"):
        a = tile.select_one("div.title a[href]")
        m = a and re.fullmatch(r"/en/code/(\d+)", a["href"])
        if m:
            items.append((m.group(1), a.get_text(strip=True)))
    return items


def last_page(html: str, cat: str) -> int:
    pages = [int(n) for n in re.findall(rf'href="/en/code/mt5/{cat}/page(\d+)"', html)]
    return max(pages, default=1)


def iter_listing(client: Client, cat: str, known: set[str], full_scan: bool):
    """Parcourt les pages de liste (plus récentes d'abord).

    En mode incrémental, s'arrête dès qu'une page entière est déjà connue.
    En mode full_scan (rattrapage initial), parcourt toutes les pages.
    """
    first = client.get(f"{BASE}/en/code/mt5/{cat}").text
    total = last_page(first, cat)
    for page in range(1, total + 1):
        html = first if page == 1 else client.get(f"{BASE}/en/code/mt5/{cat}/page{page}").text
        items = parse_listing(html)
        if not items:
            break
        print(f"  [{cat}] page {page}/{total} : {len(items)} codes", flush=True)
        yield from items
        if not full_scan and all(i in known for i, _ in items):
            break


# --------------------------------------------------------------------------- page détail

def slugify(text: str, max_len: int = 60) -> str:
    text = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode()
    text = re.sub(r"[^A-Za-z0-9]+", "-", text).strip("-").lower()
    return text[:max_len].rstrip("-") or "code"


def parse_detail(html: str, code_id: str) -> dict:
    soup = BeautifulSoup(html, "html.parser")

    ld = {}
    for s in soup.select('script[type="application/ld+json"]'):
        try:
            data = json.loads(s.string or "")
        except json.JSONDecodeError:
            continue
        if isinstance(data, dict) and data.get("@type") == "SoftwareApplication":
            ld = data
            break

    # Le JSON-LD perd certains caractères (tirets cadratins) : le <h1> est plus fiable.
    h1 = soup.select_one("h1")
    title = re.sub(r"\s+-\s+\w+ for MetaTrader \d$", "", h1.get_text(strip=True)) if h1 else ""
    title = title or ld.get("name") or f"code {code_id}"

    author_a = soup.select_one('.author-line__author a[href^="/en/users/"]')
    dates = {}
    table = soup.select_one("dl.code-table")
    if table:
        for dt in table.find_all("dt"):
            label = dt.get_text(strip=True).rstrip(":").strip().lower()
            dd = dt.find_next_sibling("dd")
            t = dd.find("time") if dd else None
            if label in ("published", "updated") and t:
                dates[label] = t.get("datetime")

    files = []
    for a in soup.select("#codeAttachments a.attach-item__link[href]"):
        href = a["href"]
        if href.startswith(f"/en/code/download/{code_id}/"):
            files.append(href)

    content = soup.select_one("#publication_content")
    if content is None:
        description_md = ld.get("description", "")
    elif html_to_md:
        description_md = html_to_md(str(content), heading_style="ATX").strip()
        description_md = re.sub(r"\n{3,}", "\n\n", description_md)
    else:
        description_md = content.get_text("\n", strip=True)

    return {
        "id": code_id,
        "title": title,
        "short_description": " ".join(ld.get("description", "").split()),
        "author": author_a.get_text(strip=True) if author_a else None,
        "author_url": BASE + author_a["href"] if author_a else None,
        "published": dates.get("published"),
        "updated": dates.get("updated"),
        "url": f"{BASE}/en/code/{code_id}",
        "files": files,
        "description_md": description_md,
    }


def normalize_source(raw: bytes) -> bytes:
    """Convertit les sources UTF-16 (fréquentes sur MQL5) en UTF-8 avec BOM, lisible par GitHub et MetaEditor."""
    if raw.startswith((b"\xff\xfe", b"\xfe\xff")):
        return "﻿".encode("utf-8") + raw.decode("utf-16").encode("utf-8")
    return raw


def write_readme(folder: Path, meta: dict, category_label: str, saved: list[str]) -> None:
    lines = [
        f"# {meta['title']}",
        "",
        f"- **Catégorie** : {category_label}",
        f"- **Auteur** : [{meta['author']}]({meta['author_url']})" if meta["author"] else "- **Auteur** : ?",
        f"- **Publié** : {meta['published'] or '?'}",
        f"- **Mis à jour** : {meta['updated'] or '-'}",
        f"- **Source** : {meta['url']}",
        f"- **Fichiers** : {', '.join(f'`{f}`' for f in saved) or 'aucun'}",
        "",
        f"> {meta['short_description']}" if meta["short_description"] else "",
        "",
        "## Description",
        "",
        meta["description_md"] or "_(pas de description)_",
        "",
    ]
    (folder / "README.md").write_text("\n".join(lines), encoding="utf-8")


def process_code(client: Client, code_id: str, cat: str, extensions: tuple[str, ...]) -> dict:
    label = CATEGORIES[cat]
    meta = parse_detail(client.get(f"{BASE}/en/code/{code_id}").text, code_id)
    folder = ROOT / label / f"{code_id}-{slugify(meta['title'])}"
    folder.mkdir(parents=True, exist_ok=True)

    saved = []
    for href in meta["files"]:
        name = Path(href).name
        if not name.lower().endswith(extensions):
            continue
        raw = client.get(BASE + href).content
        (folder / name).write_bytes(normalize_source(raw))
        saved.append(name)

    write_readme(folder, meta, label, saved)
    record = {k: v for k, v in meta.items() if k != "description_md"}
    record.update(category=label, folder=folder.relative_to(ROOT).as_posix(), saved_files=saved)
    (folder / "meta.json").write_text(json.dumps(record, indent=2, ensure_ascii=False), encoding="utf-8")
    return record


# --------------------------------------------------------------------------- index

def write_index(state: dict) -> None:
    codes = sorted(state["codes"].values(), key=lambda c: c.get("published") or "", reverse=True)
    for label in CATEGORIES.values():
        rows = [c for c in codes if c.get("category") == label]
        out = [f"# {label} MT5 ({len(rows)})", "", "| Publié | Titre | Auteur | Fichiers |", "|---|---|---|---|"]
        for c in rows:
            title = c["title"].replace("|", "\\|")
            out.append(
                f"| {(c.get('published') or '')[:10]} | [{title}]({c['folder']}/README.md) "
                f"| {c.get('author') or ''} | {len(c.get('saved_files', []))} |"
            )
        (ROOT / f"INDEX_{label}.md").write_text("\n".join(out) + "\n", encoding="utf-8")


# --------------------------------------------------------------------------- main

def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--categories", nargs="+", choices=list(CATEGORIES), default=list(CATEGORIES))
    p.add_argument("--max-new", type=int, default=0, help="nombre max de nouveaux codes par run (0 = illimité)")
    p.add_argument("--delay", type=float, default=4.0, help="pause minimale entre deux requêtes (s)")
    p.add_argument("--extensions", default=".mq5,.mqh", help="extensions à télécharger, séparées par des virgules")
    p.add_argument("--full-scan", action="store_true", help="reparcourt toutes les pages de liste")
    args = p.parse_args()
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding="utf-8", errors="replace")

    extensions = tuple(e.strip().lower() for e in args.extensions.split(",") if e.strip())
    client = Client(args.delay)
    state = load_state()
    known = set(state["codes"])
    added, errors = 0, 0
    budget_hit = False

    try:
        for cat in args.categories:
            full = args.full_scan or not state["backfill_complete"].get(cat, False)
            print(f"== {CATEGORIES[cat]} ({'scan complet' if full else 'incrémental'})", flush=True)
            cat_budget_hit = False
            for code_id, title in iter_listing(client, cat, known, full):
                if code_id in known:
                    continue
                if args.max_new and added >= args.max_new:
                    cat_budget_hit = budget_hit = True
                    break
                try:
                    state["codes"][code_id] = process_code(client, code_id, cat, extensions)
                    known.add(code_id)
                    added += 1
                    print(f"    + {code_id} {title}", flush=True)
                except Blocked:
                    raise
                except Exception as e:  # un code en erreur ne bloque pas le run ; il sera retenté
                    errors += 1
                    print(f"    ! {code_id} {title} : {e}", file=sys.stderr, flush=True)
                if added % 25 == 0:
                    save_state(state)
            if full and not cat_budget_hit and errors == 0:
                state["backfill_complete"][cat] = True
            if budget_hit:
                break
    except Blocked as e:
        # insister aggrave le blocage : on garde la progression et on reprendra au prochain run
        print(f"!! mql5.com bloque les requêtes ({e}). Arrêt du run, reprise au prochain lancement.",
              file=sys.stderr, flush=True)
    finally:
        state["last_run"] = datetime.now(timezone.utc).isoformat(timespec="seconds")
        save_state(state)
        write_index(state)

    print(f"Terminé : {added} nouveaux codes, {errors} erreurs, {len(state['codes'])} au total.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
