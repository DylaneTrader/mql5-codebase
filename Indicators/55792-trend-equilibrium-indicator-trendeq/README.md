# Trend Equilibrium Indicator TrendEQ

- **Catégorie** : Indicators
- **Auteur** : [Simon Draxler](https://www.mql5.com/en/users/faimons)
- **Publié** : 2025-06-28T12:09Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/55792
- **Fichiers** : `TrendEQ.mq5`

> Trend Equilibrium Indicator TrendEQ dynamically analyses market trends by combining momentum and volatility. By measuring momentum against market trends, TrendEQ provides a reliable measure of trend strength and direction.

## Description

[![](https://c.mql5.com/18/159/XAUUSDH1__5.png)](https://c.mql5.com/18/159/XAUUSDH1__4.png "https://c.mql5.com/18/159/XAUUSDH1__4.png")

Settings and Parameters General Parameters Momentum Period Used to calculate the number of candles for momentum. Recommended value: 14 (The higher the value, the smoother the curve, but with a lag.) Volatility period The number of candles used to calculate the volatility. Suggested value: 14 Scaling factor The scaling factor adjusts the pointer calculation to produce a readable curve. Default value: 100000 Threshold Overbought level Above which the market is considered overbought. Default Value: 100.0 Oversold Level Below this value, the market is considered oversold. Default value: -100.0 Function Trend Determination: Positive: Indicates upward momentum (bullish trend). Negative: Indicates downward momentum (bearish trend). Volatility Adjustment: This indicator adjusts the momentum calculation according to the current market volatility, providing more accurate and timely signals. Overbought/Oversold Signals: Overbought: Indicates that a price correction may be imminent. Oversold: Indicates that prices are likely to recover soon.
