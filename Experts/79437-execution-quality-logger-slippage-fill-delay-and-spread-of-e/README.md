# Execution Quality Logger - slippage, fill delay and spread of every deal

- **Catégorie** : Experts
- **Auteur** : [Augusto Martin D'anna](https://www.mql5.com/en/users/augustodanna)
- **Publié** : 2026-11-12T18:36Z
- **Mis à jour** : 2026-11-12T22:45Z
- **Source** : https://www.mql5.com/en/code/79437
- **Fichiers** : `ExecutionQualityLogger.mq5`

> Logs the slippage, fill delay and spread of every deal on the account (manual, EAs, SL/TP hits) to a CSV file and shows a live summary. It never trades.

## Description

Execution Quality Logger measures how your broker really fills your orders. For every deal on the account - manual trades, any EA, and stop loss or take profit executions - it records the price you asked for, the price you got, the difference in points, the delay from order to fill and the spread at that moment. It writes one CSV row per deal and keeps a running summary on the chart. It does not open, modify or close any trade.

![](https://c.mql5.com/18/561/eql_csv.png)

**What it records**

* **Requested price** - for market orders, the price when the order was sent; for SL/TP closes, the stop or target level.
* **Filled price** - the deal price.
* **Slippage in points** - positive = in your favour, negative = against you (buying higher or selling lower than requested).
* **Delay in milliseconds** - from the order setup time to the deal time.
* **Spread** at the moment of the deal, plus symbol, side, volume, entry/exit, magic and the reason (manual, expert, SL, TP, stop out).

Requests sent by programs on the same terminal that are rejected or requoted are also reported in the Experts log with their return code.

**Inputs**

* **CSV file** and **Use the Common\Files folder** - where the log is written (append mode, the header is written once).
* **Only this symbol** - empty = all symbols.
* **Only this magic** - -1 = all, 0 = manual trades only.
* **Show the summary on the chart** - average and worst slippage, % of negative slippage, average and maximum delay.

![](https://c.mql5.com/18/561/eql_panel.png)

**How to use it**

* Attach it to any one chart and leave it running while you or your EAs trade. Open the CSV in Excel or Python to compare brokers, sessions (for example news or the open) or account types.
* Useful before moving an EA from demo to live, and to document execution problems with a broker using real numbers.
* In the Strategy Tester it works too, but the tester fills at the requested price, so slippage there is zero by design: the value of this tool is on demo and live accounts.

**Update:** deals now wait until their order reaches the history before being logged, so the requested price and the delay are measured reliably. On servers that do not store the requested price of market orders, the quote (ask for buys, bid for sells) at the moment the order was placed is used.
