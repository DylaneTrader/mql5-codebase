# Volatility Squeeze Release Test with Control Mode

- **Catégorie** : Experts
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-12-08T07:54Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80726
- **Fichiers** : `SqueezeReleaseTest.mq5`

> A small test Expert Advisor for the volatility squeeze (Bollinger band inside the Keltner channel). It trades the release from closed bars only and has a control mode that runs the same rules without the squeeze condition.

## Description

The volatility squeeze is a popular idea: when the Bollinger band contracts until it sits inside the Keltner channel, a strong move is said to follow when the squeeze ends. This Expert Advisor was written to test that claim in the Strategy Tester. It is deliberately small, so the whole rule can be read in a few minutes and nothing else influences the result.

![](https://c.mql5.com/18/564/sq_fig1.png)

### How it works

The squeeze is on when the upper Bollinger band is below the upper Keltner line and the lower Bollinger band is above the lower Keltner line. A release is a closed bar that is out of the squeeze while the bars before it were inside. The forming bar is never read, so a signal cannot repaint and the backtest describes trades that could really have been taken.

On the bar after a release the EA opens one market position in the direction of a short momentum, close[1] - close[1+MomLookback]. The stop loss and take profit are set in ATR multiples and are attached when the position opens. The position is closed after HoldBars bars if neither level was hit. The lot is fixed and there is only one position at a time; there is no martingale and no grid.

The Control mode keeps every rule except the squeeze condition. Comparing the two modes shows what the squeeze adds, rather than what the exits do. On H1 data for USDJPY, EURUSD and gold, the release rule gave profit factors of 0.95, 0.94 and 0.97 in our tests, close to the control. The chart below shows the mean result per trade with its 95% interval.

![](https://c.mql5.com/18/564/sq_fig2.png)

### Inputs

* **Entry condition** - Release (enter on a squeeze release only) or Control (enter on any bar, without the squeeze condition).
* **Bollinger period / deviation** - Period and deviation of the Bollinger band (20 and 2.0 by default).
* **Keltner period (EMA)** - Period of the EMA that is the middle line of the Keltner channel.
* **Keltner width (ATR multiple)** - Distance of the Keltner lines from the EMA, in ATR.
* **ATR period** - ATR period used for the Keltner channel, the stop and the target.
* **Momentum lookback** - Number of bars used to decide the direction of the trade.
* **Minimum squeeze length** - How many bars the squeeze must have lasted before the release counts.
* **Hard stop loss / Take profit** - Stop and target distance in ATR multiples (take profit 0 = none).
* **Close after this many bars** - Time exit, in bars of the chart timeframe.
* **Fixed lot** - Volume of every trade. It is adjusted to the volume step and limits of the symbol.
* **Magic number** - Identifies the positions of this EA.

### Notes

Attach the EA to the chart of the symbol and timeframe you want to test (H1 was used in our tests). Before every order it checks the stops level, the freeze level and the free margin, and skips the signal if the order would be rejected. Only the ratio of the Bollinger and Keltner widths matters for the squeeze, so change one of them at a time and watch the number of trades as closely as the profit factor.

This is a research tool, not a ready trading system. Use it to check the squeeze idea on your own symbols and periods, and compare the result with the Control mode before you draw a conclusion.
