# Multi Timeframe Trend Matrix MT5

- **Catégorie** : Indicators
- **Auteur** : [Waseem Shahrukh](https://www.mql5.com/en/users/shahrukhktk)
- **Publié** : 2026-09-01T11:04Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76757
- **Fichiers** : `Multi_Timeframe_Trend_Matrix_MT5.mq5`

> A compact MT5 trend dashboard that compares EMA alignment and ADX strength across six timeframes.

## Description

Multi Timeframe Trend Matrix provides a fast overview of trend direction from M5 to D1. Each timeframe is evaluated with fast and slow exponential moving averages, current price position and ADX strength.

A green tile means price is above both averages, the fast average is above the slow average, and ADX meets the selected strength level. A red tile applies the opposite conditions. A neutral tile means the market does not currently meet either complete trend condition.

The indicator creates and reuses its indicator handles during initialization. The panel is refreshed by timer, which keeps the chart responsive and avoids repeated handle creation on every tick.

Main inputs

1. Fast EMA Period sets the responsive moving average.

2. Slow EMA Period sets the broader trend average.

3. ADX Period controls the strength calculation.

4. Minimum ADX defines the required trend strength.

5. Use Closed Bar selects confirmed values from the previous candle.

6. Panel settings control location, colors and refresh speed.

The matrix is an analysis dashboard. It does not predict performance and does not place trades.

![Multi Timeframe Trend Matrix MT5](https://c.mql5.com/18/183/Multi_Timeframe_Trend_Matrix_MT5__1.png "Multi Timeframe Trend Matrix MT5")
