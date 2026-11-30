# Trade Transaction Trace Logger MT5

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2026-08-13T15:07Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76106
- **Fichiers** : `TradeTransactionTraceCore.mqh`, `TradeTransactionTraceLoggerMT5.mq5`

> Read-only OnTradeTransaction logger that records MT5 order, deal and position lifecycle events to local CSV and the Experts Journal.

## Description

## Trade Transaction Trace Logger MT5

![Trade transaction lifecycle diagnostics](https://c.mql5.com/18/182/trade-transaction-trace-cover-750x500__1.png "Trade transaction lifecycle diagnostics")

Trade Transaction Trace Logger is a read-only Expert Advisor for diagnosing the lifecycle of MT5 orders, deals, and positions. It records OnTradeTransaction events in their arrival order to a local CSV file and can mirror a compact line to the Experts Journal.

### What it records

* Monotonic event sequence and server time.
* Transaction type, symbol, and resolved magic number.
* Order, deal, and position tickets.
* Order type, state, deal type, price, trigger, Stop Loss, Take Profit, and volume.
* Trade request action and server result retcode/comment.

When an event does not carry full context, the included core resolves the symbol and magic number from the request, live order, order history, deal history, or position when available.

### Inputs

* **InpSymbolScope**: trace the current chart symbol or all symbols.
* **InpMagicFilter**: use -1 for every magic number, or specify one exact magic number.
* **InpCSVFileName**: name of the local CSV report.
* **InpUseCommonFolder**: save in the terminal Common Files folder when true.
* **InpPrintJournal**: mirror compact event lines to the Experts Journal.

### Usage

1. Attach the EA to any chart. No specific symbol or timeframe is required.
2. Choose the symbol and magic-number scope.
3. Reproduce the placement, modification, fill, cancellation, or history transition you want to diagnose.
4. Remove the EA and inspect the CSV in the terminal Files or Common Files folder.

### Safety and privacy

The public logger sends no trade requests and contains no DLL or WebRequest call. It does not place, modify, close, or delete orders. Review comments and ticket identifiers before sharing a trace file. Use a demo account first when diagnosing an unfamiliar trading workflow.

The attached TradeTransactionTraceCore.mqh include file contains the reusable context-resolution, filtering, and CSV-writing functions used by the EA.
