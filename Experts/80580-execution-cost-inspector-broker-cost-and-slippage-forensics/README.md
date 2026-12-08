# Execution Cost Inspector — Broker Cost and Slippage Forensics

- **Catégorie** : Experts
- **Auteur** : [Maksim Agarkov](https://www.mql5.com/en/users/mak7u)
- **Publié** : 2026-12-08T09:24Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80580
- **Fichiers** : `ExecutionCostInspector.mq5`

> Read-only MetaTrader 5 utility that breaks down commissions, swaps, entry/exit slippage, and estimated spread cost per MagicNumber, with 7D/30D/90D/YTD/ALL filtering, Strategy Tester sample demo mode, and one-click CSV ledger export.

## Description

**Execution Cost Inspector** is a standalone, read-only account forensics Expert Advisor (Utility) for MetaTrader 5. Standard account statements mix gross price returns with explicit and hidden execution friction, making it difficult to see how much edge each automated strategy loses to broker fees.

This utility scans your account deal history in two passes, pairs closing deals ( DEAL\_ENTRY\_OUT / INOUT ) with their original entry orders, and breaks down net PnL, commission, overnight swap, entry/exit slippage, and estimated spread drag per MagicNumber .

![Execution Cost Inspector Dashboard](https://c.mql5.com/18/563/execution-cost-inspector-dashboard__1.png)

Execution Cost Inspector dashboard running in Strategy Tester sample mode

### Key Features

* **Two-Pass Position Reconstruction:** aggregates entry and exit commissions, swaps, fees, and requested-vs-fill price slippage across closed deals.
* **Interactive Views & Timeframes:** switch instantly between *Execution Costs* (Commission, Swap, Slippage, Spread, Cost Drag %) and *Magic Ledger* (Win Rate, Profit Factor, Gross/Net PnL, Max DD %) over 7D, 30D, 90D, YTD, or ALL history.
* **One-Click CSV Export:** saves a structured per-MagicNumber ledger to MQL5\Files\ExecutionCostInspector\CostLedger\_YYYYMMDD.csv .
* **Strategy Tester Preview Mode:** when launched in the Strategy Tester, it loads a realistic multi-Magic sample dataset so you can inspect the interface safely before attaching it to a live account.
* **Strictly Read-Only:** never opens, modifies, or closes orders, uses zero DLL calls, and makes no external network requests.

### Input Parameters

* **InpDefaultRange** ( ENUM\_ECI\_RANGE ) — initial lookback period ( 7D , 30D , 90D , YTD , or ALL ).
* **InpFilterMagic** ( long ) — inspect a specific MagicNumber, or set to -1 to include all Expert Advisors.
* **InpIncludeManual** ( bool ) — include or exclude manual trades ( Magic = 0 ).
* **InpPanelX / InpPanelY** ( int ) — dashboard offset on the chart in pixels.
* **InpRefreshSec** ( int ) — live history auto-refresh interval in seconds (minimum 5 ).

### Usage & Related Utilities

Attach the utility to any symbol and timeframe (for example, EURUSD H1 ). It operates purely on terminal deal history and current open floating PnL.

If you prefer ready-to-run terminal installation without compiling source code, you can also find the compiled free edition [Execution Cost Inspector in MQL5 Market](/en/market/product/214472). For automated backtest-vs-live HTML report comparison and daily PnL correlation matrices, see [Portfolio Drift Auditor](/en/market/product/214477).
