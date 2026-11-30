# Order Watchdog - alerts on unknown magic, duplicates, no SL, stop outs (read-only)

- **Catégorie** : Experts
- **Auteur** : [Manit Chin](https://www.mql5.com/en/users/manuay.17)
- **Publié** : 2026-10-23T18:50Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78748
- **Fichiers** : `OrderWatchdog.mq5`

> Read-only watchdog for MT5: alerts on unknown magic numbers, duplicate positions after reconnects, missing SL, stop outs and what happened while it was off. Never trades.

## Description

**Order Watchdog** is a read-only Expert Advisor that watches your whole MT5 account and tells you when something looks wrong. On a live or demo chart it never opens, closes or modifies anything. It only reads positions, orders and deal history, and sends you an alert.

It is meant for people who run one or more EAs on their own PC or on a VPS and want to know quickly when a "ghost" trade appears, for example after a reconnect, a restart or a broker issue.

![Order Watchdog panel and alerts](https://c.mql5.com/18/560/OrderWatchdog_750x500__1.png)

### What it alerts on

* **Unknown magic numbers**: positions or pending orders whose magic number is not in your list (manual trades can be allowed).
* **Duplicate positions**: more positions than you allow for the same magic number, symbol and direction (for example two buys after a reconnect).
* **No stop loss**: one of your positions still has no SL after a grace period.
* **Stop outs**: positions closed by the broker because of a margin stop out.
* **SL slippage**: a stop loss that filled more points worse than your limit.
* **While it was off**: on start it reads the deal history and reports unknown-magic positions that were opened and stop outs that happened while the watchdog was not running.

### Quick start

1. Attach the EA to any one chart (it watches all symbols).
2. Enter your EAs' magic numbers in **InpMagics**, for example 12345, 500000-500063 . Ranges and lists both work.
3. Optional: set **InpMaxPerMagic** (for example 1) and turn on **InpRequireSL**.
4. Alerts go to the MT5 mobile app (push), a CSV log, and optionally Telegram.

### Design choices

* One alert per issue until the issue goes away. Alerts found in one scan are merged into one message, so there is no alert storm and the MT5 push limit is not reached.
* Alerted issues and the "last seen" time are kept in a state file, so a restart neither repeats old alerts nor forgets the downtime.
* Scans only run while the terminal is connected. The downtime check waits until the connection has been up for 15 seconds.
* Invalid inputs stop the EA at start: a malformed magic list, a symbol that does not exist on your account (for example a missing suffix), or a check that needs magic numbers when none are given.
* **InpRunWhere** lets you run it anywhere, only on an MQL5 VPS, or only on your PC.
* Telegram is optional and only used from the timer. Add https://api.telegram.org to Tools > Options > Expert Advisors > Allow WebRequest.

### Strategy Tester

In the tester, **InpTesterDemo** opens a few example trades (an unknown magic number, a duplicate without SL, then closes them) so you can see the alerts. This only happens in the Strategy Tester. A built-in self-test (**InpRunSelfTest**) checks the input parsing and alert logic.

### What was tested

* Compiled with 0 errors and 0 warnings. Self-test: 35 checks passed.
* Strategy Tester runs on EURUSD and XAUUSD: unknown magic, duplicate and no-SL alerts were raised once per issue, with no repeats.
* Live demo account (hedging, EURUSD): an unknown-magic position was reported at once, two positions with the same magic raised one DUPLICATE alert, and both raised NO\_SL after the grace period.
* After a restart nothing was reported again. An unknown-magic position opened while the watchdog was off was reported about 20 seconds after it came back (OFFLINE\_EVENTS). Closing the test positions raised no false alerts.
* Without a MetaQuotes ID the push fails with one clear message in the Experts log (error 4517) instead of repeating.
* Not yet confirmed: push delivery to a phone, Telegram, SL slippage and real stop outs. Please report anything that does not work as described.

Free to use. Feedback in the comments is welcome.
