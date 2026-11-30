# No Hedge Guard - close the newer side when a buy and a sell are open on one symbol

- **Catégorie** : Experts
- **Auteur** : [Augusto Martin D'anna](https://www.mql5.com/en/users/augustodanna)
- **Publié** : 2026-11-17T00:50Z
- **Mis à jour** : 2026-11-17T08:05Z
- **Source** : https://www.mql5.com/en/code/79682
- **Fichiers** : `NoHedgeGuard.mq5`

> Closes the newer side when a buy and a sell are open on the same symbol (manual trades or any EA). For prop firm accounts that forbid hedging. Never opens trades.

## Description

![](https://c.mql5.com/18/561/cb_nohedge__1.png)

No Hedge Guard keeps a hedging account free of hedges. If a buy and a sell are open on the same symbol at the same time, it closes the newer side at once. It works for manual trades and for any EA, and it never opens trades.

Many prop firms do not allow hedging, and when two EAs trade the same symbol a hedge can appear by accident. Attach it to one chart and it watches the whole account.

### How it works

* OnTradeTransaction reacts to every new deal, and a 1-second timer checks again.
* For each symbol it finds the oldest watched position (POSITION\_TIME\_MSC) and closes every newer position in the opposite direction.
* Alert-only mode, optional magic number filter (0 = manual trades), status on the chart.

### Inputs

* When a hedge appears: close the newer opposite position, or alert only
* Symbols to watch: all symbols or only the chart symbol
* Magic numbers to watch, comma separated (empty = all)
* Popup alert, status on the chart

### Notes

* It closes the position right after it opens; it cannot stop the order from being sent. Fix the cause too (for example, two EAs in opposite directions on one symbol).
* On netting accounts a hedge is impossible, so there is nothing to do.
* Tested on a MetaQuotes demo: a buy from one EA and a sell from another on EURUSD, the sell was closed immediately.
