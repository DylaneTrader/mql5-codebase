# MTF Trend Dashboard — trend, position and volatility on six timeframes at a glance

- **Catégorie** : Indicators
- **Auteur** : [Shipra Gupta](https://www.mql5.com/en/users/sgupta30)
- **Publié** : 2026-11-18T13:11Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79756
- **Fichiers** : `MTFTrendDashboard.mq5`

> One on-chart table for M15, H1, H4, D1, W1 and MN1: EMA slope, price vs EMA, Donchian position, ATR percentile and a combined UP / DOWN / RANGE regime. Completed bars only. Any symbol.

## Description

[![](https://c.mql5.com/18/561/01_main__9.png)](https://c.mql5.com/18/561/01_main__8.png "https://c.mql5.com/18/561/01_main__8.png")

## What you see

Each row is a timeframe and each column answers one question:

[![](https://c.mql5.com/18/561/03_columns__3.png)](https://c.mql5.com/18/561/03_columns__2.png "https://c.mql5.com/18/561/03_columns__2.png")

| Column | Question | Colours |
| --- | --- | --- |
| EMA slope | Is the EMA rising or falling over the last *k* bars? | green / red |
| vs EMA | Is the last close above or below the EMA? | green / red |
| Donchian | Where is the close inside the last N-bar range (0–100%)? | green > 80%, red < 20% |
| ATR pct | How high is volatility versus the last 250 bars? | blue < 20% (quiet), orange > 80% (hot) |
| REGIME | Do slope and side agree? | UP / DOWN / RANGE |

## When timeframes align

[![](https://c.mql5.com/18/561/02_aligned_uptrend__3.png)](https://c.mql5.com/18/561/02_aligned_uptrend__2.png "https://c.mql5.com/18/561/02_aligned_uptrend__2.png")

Trend-breakout systems earn most of their profit when the higher timeframes agree. A column of **UP** from H1 to MN1, with Donchian position near 100%, is the classic condition for long breakouts on gold. A mix of UP and DOWN tells you that the market is in a correction or a range, which is a reason to reduce risk or stand aside.

## Inputs

| Input | Default | Description |
| --- | --- | --- |
| Trend EMA period | 100 | EMA on every timeframe |
| EMA slope look-back | 3 | Completed bars for the slope |
| Donchian length | 50 | Range for the position % |
| ATR percentile look-back | 250 | Bars for the volatility rank |
| X / Y offset, corner | 12 / 24, right upper | Layout |
| Background | dark | Panel colour |

## Implementation notes

* Uses one EMA and one ATR handle per timeframe and refreshes every 5 seconds.
* Reads completed bars only (shift 1), so the table never changes on the forming bar.

// regime rule used by the dashboard int regime = (slope>0 && close>ema) ? 1 : ((slope<0 && close<ema) ? -1 : 0); // UP / DOWN / RANGE

**Author:** [Shipra Gupta (SGupta30)](/en/users/sgupta30) · the author's gold trend EAs use this kind of higher-timeframe regime filter.
