# Archive MQL5 Code Base (MetaTrader 5)

Archive automatique des **Experts (EA)** et **Indicateurs** MT5 publiés sur la
[MQL5 Code Base](https://www.mql5.com/en/code) : codes sources et descriptions.

## Organisation

```
Experts/<id>-<titre>/        un dossier par EA
Indicators/<id>-<titre>/     un dossier par indicateur
    *.mq5, *.mqh             sources (UTF-16 converti en UTF-8 avec BOM)
    README.md                titre, auteur, dates, lien, description complète
    meta.json                métadonnées
INDEX_Experts.md             tableau récapitulatif, du plus récent au plus ancien
INDEX_Indicators.md
data/state.json              état du scraper (codes déjà récupérés)
scraper/mql5_codebase.py     le scraper
```

## Fonctionnement incrémental

- `data/state.json` liste les codes déjà récupérés ; ils ne sont jamais retéléchargés.
- **Premier remplissage** : toutes les pages de liste sont parcourues (environ 1 700 EA et
  5 900 indicateurs). Avec `--max-new`, le rattrapage s'étale sur plusieurs runs.
- **Ensuite** : le scraper lit les pages les plus récentes et s'arrête dès qu'une page
  entière est déjà connue.
- Un code en erreur n'est pas enregistré : il sera retenté au run suivant.

## Utilisation locale

```bash
pip install -r requirements.txt
python scraper/mql5_codebase.py                         # incrémental, sans limite
python scraper/mql5_codebase.py --max-new 100           # 100 nouveaux codes au plus
python scraper/mql5_codebase.py --categories indicators # une seule catégorie
python scraper/mql5_codebase.py --extensions .mq5       # uniquement les .mq5
```

Une pause de 4 à 6,5 s sépare deux requêtes (`--delay`). mql5.com bloque les IP trop
insistantes (HTTP 403 ou connexion coupée) : dans ce cas le scraper sauvegarde sa
progression et s'arrête. Il reprendra au lancement suivant.

## GitHub Actions

`.github/workflows/scrape.yml` tourne deux fois par jour (03:00 et 15:00 UTC, et à la
demande via *Run workflow*), récupère jusqu'à 300 nouveaux codes par run et committe le
résultat. Le remplissage initial prend environ deux semaines, puis chaque run ne
récupère que les nouveautés.

## Licence des codes

Les codes restent la propriété de leurs auteurs et sont soumis aux conditions de
la MQL5 Code Base. Ce dépôt est une archive personnelle : gardez-le **privé**.
