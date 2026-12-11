# Algo: Median and ROC Momentum Continuation on Closed Bars — USDJPY H1

- **Catégorie** : Experts
- **Auteur** : [Christophe Trouillas](https://www.mql5.com/en/users/metasignalspro)
- **Publié** : 2026-12-10T17:53Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80843
- **Fichiers** : `MSP_Open_Alpha_2.mq5`

> Open-source educational EA (MSP Open Alpha #2) a single-position trend-continuation system for USDJPY H1 that combines a median price level with a rate-of-change (ROC) momentum filter, released for beginners to study median calculation, signal-based exits, preflight order validation and risk-based lot sizing. This code demonstrates how a strategy computes a median of past closes and a rate of change on completed bars only, so signals never repaint, exits on a closed-bar signal (price back across the median) before looking for any new entry, wraps CTrade with an OrderCheck preflight that blocks invalid or margin-breaking requests, and sizes each trade from a fixed stop-loss and risk percentage, with entries restricted to a configurable broker server-time window.

## Description

**[ Join the MetaSignalsPro public group: every new Open Alpha, its source code and its test notes, announced there first ]**

### What we propose

* **Open source strategies from our** research lab.
* Not throwaway demos: each Alpha is **a complete, readable strategy**, tested over several years in the Strategy Tester, with its results and its limits documented below.
* But it does **not** meet our criteria for the professional range.
* So instead of shelving it, we publish it: **a strong educational starting point**, fully readable and testable.

### Strategy Logic

**Typology**

* Trend-continuation system on closed H1 bars, distributed for USDJPY: trades in the direction of price relative to a median level, only when momentum confirms.
* Single-position design ("one trade at a time"): a new signal is ignored while any strategy position or pending order is still open — no pyramiding.
* Entries are restricted to a broker server-time window (07:00–17:00); open positions can be held overnight and over several days.

**Entries**

* Signals are evaluated once per new bar ( IsNewBar ), using only completed bars ( iClose / CopyClose from shift 1) — entries never repaint.
* Buy: the last closed bar is above the median of 25 earlier closes (bars 26 to 50 back), and the 6-bar rate of change is above +0.1%.
* Sell: the exact mirror image (close below the median and 6-bar rate of change below −0.1%).
* Executed as market orders at the current ask/bid.

**Exits**

* Every position carries a stop-loss at a fixed percentage of the entry price (1% by default).
* No take-profit (TP = 0).
* Signal-based exit ( ShouldExitOnCompletedBar ): as soon as a bar closes back across the median, the position is closed; no new entry is taken on that bar.

**Capital Protection**

* Risk-based position sizing: a fixed percentage of the balance (1% by default) is risked per trade; lot size is derived from the stop-loss distance using tick size, tick value and lot step, then clamped to the broker's min/max volume. On small balances, the minimum-lot floor can mean more than 1% risk per trade.
* Preflight OrderCheck on every order: new orders are rejected when free margin is insufficient and no-change SL/TP modifications are rejected, while position-reducing and closing orders are always allowed.
* Stop-loss prices are normalized to the tick size and checked against the broker's minimum stop distance ( SYMBOL\_TRADE\_STOPS\_LEVEL ) before sending.
* MagicNumber + comment ownership tags ensure the EA only scans and manages its own positions and orders.

**What Beginners Can Learn**

* How to compute a median of past closes with CopyClose + ArraySort , handling odd and even window sizes.
* How to measure a rate of change on closed bars only ( iClose at shifts 1 and 1 + lookback ) so signals never repaint.
* How to write a signal-based exit that is checked once per bar, before any new entry.
* How to subclass CTrade and route every order through a preflight ( OrderCheck ) that rejects no-change SL/TP modifications, blocks new orders on insufficient free margin, yet still allows position-reducing and closing requests when margin is short.
* How to compute position size from a stop-loss percentage and a per-trade account risk percentage, and why the broker's minimum lot changes the real risk on small accounts.
* How to normalize prices to the tick size ( MathFloor / MathCeil ) and respect the minimum stop distance.
* How to restrict entries to a server-time window with TimeTradeServer and MqlDateTime .

**Inputs**

* RiskPercent — account risk per trade, in percent (1.0 = 1% of balance).
* StopLossPercent — stop-loss distance as a percent of the entry price (1%).
* MedianLookback — number of closes used for the median (25).
* ROCLookback — rate-of-change period, in bars (6).
* ROCThresholdPercent — minimum rate of change to confirm a signal, in percent (0.1).
* UseFilters — enables the server-time entry window (true).

**Constants (Not User Inputs)**

* MagicNumber: 500601 .
* Strategy comment: "DualLookbackMedianROCContinuat" .
* Entry window: SessionStartHour = 7, SessionEndHour = 17 (server time).
* One strategy position at a time; take-profit is not used (TP = 0).
* Symbol and timeframe follow the chart the EA is attached to ( \_Symbol / PERIOD\_CURRENT ); the code is distributed for USDJPY H1.

**Setup**

* Attach to a USDJPY H1 chart (the EA trades whatever symbol and timeframe the chart provides).
* Works on both hedging and netting accounts; the preflight detects position-reducing orders in either margin mode.
* Recommended broker: any broker with USDJPY H1 history available (e.g., IC Markets). Recommended balance: 1,000 USD or more with default inputs.
* The report below uses the "1 minute OHLC" model without commission, on 2020.01.01 – 2026.12.10. Re-test with "Every tick based on real ticks" and your own commission before drawing conclusions.

### **Backtest Results — USDJPY H1, 2020.01.01 – 2026.12.10**

Broker: IC Markets (EU) Ltd · USD account · initial deposit 1,000.00 · leverage 1:100 · "1 minute OHLC" model · no commission · history quality 100% (43,204 bars / 10,183,035 ticks) · all inputs at defaults.

| Metric | Value |
| --- | --- |
| Total net profit | +547.48 USD (+54.75% on the 1,000 USD deposit) |
| Profit factor | 1.32 (gross profit 2,283.91 vs gross loss −1,736.43) |
| Win rate | 30.65% — 305 of 995 trades (longs 34.88% won, shorts 26.10% won) |
| Expected payoff | +0.55 USD per trade |
| Max drawdown | Balance: 103.75 USD (7.24%) · Equity: 130.11 USD (8.92%) |
| Recovery factor / Sharpe ratio | 4.21 / 1.14 |
| Largest win / largest loss | +60.85 / −10.28 USD (avg win +7.49 vs avg loss −2.52) |
| Max consecutive losses | 16 trades (−30.13 USD total) |
| Average holding time | 32h 41m (min 1h, max 371h) |
| Margin level at end | 9,919.40% (0.01 lot on every trade) |

**What the numbers show:**

* Low win rate, positive expectancy: about 3 trades in 10 are winners, and the average win (+7.49) is about 3 times the average loss (−2.52). The edge comes from payoff asymmetry.
* Most losing trades end on the median exit, well before the stop-loss: average loss −2.52 USD against a largest loss of −10.28 USD.
* Losing streaks are part of the design: up to 16 consecutive losses in the test.
* Every calendar year from 2020 to 2026 closed positive in this test; 2022 alone contributed about 31% of the total net profit.

*Note: these results come from one broker, one symbol, one period and one set of inputs, on a 1,000 USD backtest using the "1 minute OHLC" model and no commission. They show how the code behaves in the Strategy Tester — they are not a promise of future results (see Risk Warning below). Equity curve image at the bottom of this post.*

**Risk Warning** This is an educational code sample, not a production-ready signal service. Past backtest performance does not guarantee future results. No trading system wins every trade. Use demo accounts first. The author assumes no liability for live trading losses.

  

[![](https://c.mql5.com/18/564/ReportTester-13150639__1.png)](https://c.mql5.com/18/564/ReportTester-13150639.png "https://c.mql5.com/18/564/ReportTester-13150639.png")

[![](https://c.mql5.com/18/564/ReportTester-13150639-hst__1.png)](https://c.mql5.com/18/564/ReportTester-13150639-hst.png "https://c.mql5.com/18/564/ReportTester-13150639-hst.png")
