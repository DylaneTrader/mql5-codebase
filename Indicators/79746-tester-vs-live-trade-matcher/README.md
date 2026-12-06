# Tester vs Live Trade Matcher

- **Catégorie** : Indicators
- **Auteur** : [Thanh Trung Tran](https://www.mql5.com/en/users/pa_babyboy14288)
- **Publié** : 2026-11-18T09:01Z
- **Mis à jour** : 2026-11-18T10:00Z
- **Source** : https://www.mql5.com/en/code/79746
- **Fichiers** : `TesterVsLive.mq5`

> A free, read-only MetaTrader 5 utility: it reads a Strategy Tester report (MT5 or MT4 .htm) and matches every backtest trade with your account history or with a second report. It shows the match rate, missed and extra trades, slippage, delay, real costs and how much of the backtest edge survives live.

## Description

A backtest looks great. Then the EA runs live and the numbers are different, and nobody can say why. Was it slippage, missed signals, a restart or a manual trade? Or was the backtest flattering?

Tester vs Live Trade Matcher answers that trade by trade, on MetaTrader 5. It never opens, modifies or closes orders.

![](https://c.mql5.com/18/561/tvl_02_light_750.png)

**What you get:**

* **Verdict:** green (live matches the backtest), amber (partly matches) or red (live differs).
* **Trade match:** trades on each side and the match rate (Jaccard); trades the backtest took but live missed, and what they earned; extra live trades the backtest never took.
* **Execution:** average entry slippage, exit slippage and entry delay, plus trades where one side hit SL/TP and the other did not.
* **Result:** price distance captured on matched trades, backtest vs live (independent of lot size); the % of the backtest edge retained live; real commission and swap on both sides.
* **Largest gaps:** the 5 matched trades where live did worst against the backtest. Click a row to jump to that trade.
* **Chart marks:** blue ring = backtest entry, orange dot = live entry, dotted lines from entry to exit; red x = missed by live, magenta x = extra on live. Every mark has a tooltip.
* **CSV export** of the full trade-by-trade table.

![](https://c.mql5.com/18/561/tvl_01_dark_750.png)

**Two modes:**

1. **Report vs account history:** the main use. Works on hedging and netting accounts.
2. **Report vs a second report:** compare two brokers, two data feeds, or two versions of an EA.

**Quick start:**

1. Save the Strategy Tester report as HTML (MetaTrader 5 and MetaTrader 4 reports both work).
2. Copy the .htm file to MQL5\Files (File > Open Data Folder > MQL5 > Files).
3. Attach the tool to a chart of the traded symbol. Set the report file name and the EA's magic number.
4. Read the panel. **Run** re-reads everything, **CSV** writes the table, **Marks** shows or hides the trades, **Go** scrolls to the last compared trade. Click the title to fold the panel.

Nothing found? The panel says why and what to do (file not in the Files folder, no closed trades for that symbol or magic number, report and account do not overlap in time).

**How matching works:**

* Only closed trades are used, within the window where both sides overlap.
* Backtest trades are processed in time order. Each takes the nearest unused live trade in the same direction within the tolerance (default 180 s).
* Match rate = matched / (backtest + live - matched). Slippage is signed: positive means live got a worse price.
* Partly closed positions use the volume-weighted exit price.

**Tested:** on 11 pairs of real MetaTrader 5 and MetaTrader 4 reports the panel gives exactly the same numbers as an independent reference script, and an end-to-end test with 184 trades (hedging, partial closes, stop loss, take profit and manual exits) matched 184 of 184.

The verdict thresholds are practical rules of thumb, not statistics: green = match at least 90 % and edge retained at least 80 %; amber = at least 70 % and 50 %. For grid or basket EAs, lower the match tolerance.

Free to use, modify and share (MIT). No warranty, and nothing here is trading advice.
