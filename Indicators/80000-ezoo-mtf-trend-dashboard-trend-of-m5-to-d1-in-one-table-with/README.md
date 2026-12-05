# EzoO MTF Trend Dashboard - trend of M5 to D1 in one table with EMA and RSI

- **Catégorie** : Indicators
- **Auteur** : [Vinay Saini](https://www.mql5.com/en/users/ezoobots)
- **Publié** : 2026-11-24T12:39Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80000
- **Fichiers** : `EzoO_MTF_Trend_Dashboard.mq5`

> Multi-timeframe trend table (M5, M15, M30, H1, H4, D1): price vs fast EMA vs slow EMA, RSI for each timeframe and an overall bias.

## Description

![](https://c.mql5.com/18/562/mtf_dashboard.png)EzoO MTF Trend Dashboard shows the trend of six timeframes in one small table, so you can check the bigger picture without switching charts.

For every timeframe (M5, M15, M30, H1, H4 and D1) it compares the close with a fast and a slow EMA:

- UP: close above the fast EMA and the fast EMA above the slow EMA.

- DOWN: close below the fast EMA and the fast EMA below the slow EMA.

- FLAT: anything else.

The RSI value of each timeframe is shown next to it. The last row gives an overall bias: BULLISH when at least four timeframes are UP and none is DOWN, BEARISH for the opposite, otherwise MIXED.

By default the last closed candle is used, so the table does not flicker while a candle is forming. Indicator handles are created once and only read with CopyBuffer, so the dashboard is light on CPU.

Inputs: fast EMA, slow EMA and RSI periods, use closed candle, corner, X/Y offset, colours for UP / DOWN / FLAT, text and background.

The indicator does not trade.
