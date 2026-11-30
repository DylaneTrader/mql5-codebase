# Popular MACD Strategy from Viral YouTube Video (3.5M+ Views)

- **Catégorie** : Experts
- **Auteur** : [Peter Mueller](https://www.mql5.com/en/users/mullerp04)
- **Publié** : 2025-07-28T11:02Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/61998
- **Fichiers** : `ExpertFunctions.mqh`, `SupportResistance.mq5`, `TradingLab_Best_MACD_Strategy.mq5`

> An automated Expert Advisor that implements a popular MACD-based strategy as seen in a viral YouTube video with over 3.5 million views. Combines MACD crossovers, trend filtering with the 200 MA, and support/resistance detection.

## Description

This Expert Advisor is based on a MACD crossover strategy with trend filtering and support/resistance confirmation. The logic is built according to the most common interpretation of such strategies, using standard indicators. The code is full of comments explaining every line of code step by step.

The Strategy Components are simple:

* **MACD Crossovers:**Standard MACD settings (Fast: 12, Slow: 26, Signal: 9) are used to detect momentum shifts**:**
* **Trend Filter:** A 200-period moving average filters trades: Only buys are allowed above the MA, and sells if the price is below the MA
* **Support/Resistance Condition:**Trades are only allowed if price has recently touched a key **support or resistance level**. These levels are detected using a custom SupportResistance indicator (included as external dependency), based on the relative highs/lows of the last 10 and 20 candles.
* **Signal Validity Window:**To avoid missing setups due to timing mismatch, the EA uses a configurable time window to "remember" support/resistance and MACD signals ( SignalValidity parameter).
* **Risk Management:**Stop loss is placed a fixed number of points (specified by the user) from the 200 MA. and the Take profit is automatically calculated as 1.5× the stop loss distance

---

### Input Parameters

| Parameter | Description |
| --- | --- |
| SignalValidity *(int)* | Number of candles a signal remains valid after appearing (default: 7) |
| Lotsize *(double)* | Trade volume for each order |
| SLPointDistanceFromMA *(int)* | Distance (in points) between the MA and the stop loss level |

![Backtest results on GBPJPY for the last 2 years](https://c.mql5.com/18/165/Backtest_on_GBPJPY.png "Backtest results on GBPJPY for the last 2 years")

![Visualization of the strategy](https://c.mql5.com/18/165/Strategy_display.png "Visualization of the strategy")

![Input parameters](https://c.mql5.com/18/165/Inputs.png "Input parameters")
