# EMA Crossover Alert

- **Catégorie** : Indicators
- **Auteur** : [Bassam Saeed Al-saadawi Mubarak](https://www.mql5.com/en/users/bassamsaeed85)
- **Publié** : 2026-12-11T07:41Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80859
- **Fichiers** : `EMA_Crossover_Alert.mq5`

> Draws fast and slow EMAs (default 9/21), marks bullish/bearish crossovers with arrows, and sends popup or push alerts. Free indicator by Bassam Saeed MQL5 EA and Python automation developer.

## Description

Draws fast and slow EMAs (default 9/21), marks bullish/bearish crossovers with arrows, and sends popup or push alerts. Free indicator by Bassam Saeed — MQL5 EA and Python automation developer.

Overview

EMA Crossover Alert is a simple trend-following indicator for MetaTrader 5. It plots two exponential moving averages on the main chart window: a fast EMA with a default period of 9 and a slow EMA with a default period of 21. The fast average reacts more quickly to recent price changes, while the slow average describes the broader short-term trend. When the fast EMA crosses the slow EMA, the indicator marks the event directly on the chart with an arrow and can notify the trader, so a change in momentum does not have to be spotted by watching the chart continuously.

![EMA Crossover Alert chart](https://c.mql5.com/18/564/ema-chart-small__1.jpg "EMA Crossover Alert chart")

How it works

On every bar the indicator calculates both exponential moving averages and compares their relative position with the previous bar. A bullish crossover occurs when the fast EMA moves from below the slow EMA to above it. This suggests that recent prices are rising faster than the previous trend and that upward momentum is strengthening. A bearish crossover occurs when the fast EMA moves from above the slow EMA to below it, suggesting that downward momentum is strengthening. The corresponding arrow is drawn near the crossover bar, making historical signals easy to review and compare with the price action that followed them.

Alerts

In addition to the arrows, the indicator can send popup alerts in the terminal and push notifications to a mobile device. This is useful for traders who monitor several symbols or timeframes and do not want to keep every chart open. The alert identifies the crossover event so the trader can open the chart, check the current market context, and decide whether the signal fits their own trading plan. The indicator itself does not open, modify, or close any trades.

Inputs and settings

The fast and slow EMA periods can be adjusted in the indicator inputs. The default 9 and 21 combination is a common starting point, but shorter periods react faster and produce more signals, while longer periods are smoother and produce fewer, later signals. Alert options allow the popup and push notifications to be enabled or disabled according to the trader's preference. Experiment with the settings on the symbol and timeframe you trade, because a combination that works well on one market may be too sensitive or too slow on another.

How to use it

Attach the indicator to a chart and choose the EMA periods and alert options in the settings window. A bullish arrow can be treated as a prompt to look for long opportunities, for example after a pullback toward the moving averages, while a bearish arrow can prompt a search for short opportunities. Many traders combine crossover signals with additional confirmation such as support and resistance levels, candlestick patterns, a higher-timeframe trend filter, or a volatility indicator. Waiting for a bar to close before acting on a crossover can also reduce signals that disappear while the current bar is still forming.

Limitations and risk warning

Moving average crossovers are lagging signals: they confirm a move that has already begun rather than predicting turning points. In ranging, sideways markets the two averages can cross repeatedly and generate false signals, a situation often called whipsaw. No indicator can guarantee profitable trades, and past signals on a chart do not guarantee future results. Always test the indicator on a demo account first, use sensible position sizing and stop-loss orders, and never risk money you cannot afford to lose. This free indicator is provided for educational  and analytical purposes and is not financial advice.
