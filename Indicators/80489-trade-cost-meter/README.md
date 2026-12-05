# Trade Cost Meter

- **Catégorie** : Indicators
- **Auteur** : [Andrii Lysenko](https://www.mql5.com/en/users/lap1108)
- **Publié** : 2026-12-04T10:09Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80489
- **Fichiers** : `TradeCostMeter.mq5`

> Shows the real cost of a trade on the current symbol (spread, commission, swap) and which share of your risk (R) it takes on every timeframe from M1 to D1.

## Description

Every trade pays the spread and often a commission. On a daily chart this is nothing, but on low timeframes the stop is small, and the same costs can take a large part of the risk of every trade. A strategy that looks fine before costs can lose money after them. This indicator shows the numbers for the current symbol directly on the chart.

It measures the spread (now, average and maximum over the last ticks), adds the commission you enter, shows the swap for one night and the day of the triple swap, and calculates the cost of a round trip for 1 lot. Then, for every timeframe from M1 to D1, it compares this cost with a typical stop of N x ATR and shows which share of the risk (R) the costs take.

![Trade Cost Meter on XAUUSD H1](https://c.mql5.com/18/563/trade_cost_meter_gold.png "Trade Cost Meter on XAUUSD H1")

### How to read it

* **Green**: costs take less than 3% of R (by default). The timeframe is cheap to trade.
* **Orange**: between 3% and 10% of R. Costs are noticeable; the strategy needs a real edge to pay them.
* **Red**: more than 10% of R. A large part of every trade goes to the broker.

Example from the picture (XAUUSD, demo account, spread 0.15): with a stop of 1.5 ATR the costs take 6.2% of R on M1, 2.4% on M5 and only 0.5% on H1. On a wider spread or with a commission the numbers on low timeframes grow quickly.

### Input parameters

* **Commission per 1 lot per side**, in account currency (0 if your account has no commission). Brokers show it in the account conditions.
* **Stop distance, x ATR** (default 1.5) and **ATR period** (default 14): the typical stop used for the estimate.
* **Ticks for the average and maximum spread** (default 5000).
* **Red and green thresholds** in % of R.
* **Panel corner**.

### Notes

* Spread and swap are converted to money with the symbol's tick value, so the panel works for Forex, metals, indices and CFDs. Swaps in interest modes are shown as an approximation.
* Comparing two account types of the same broker (with and without commission) is a typical use: enter the commission and look at the round-trip cost.
* The panel refreshes every 5 seconds, also when there are no ticks. The indicator does not trade.
