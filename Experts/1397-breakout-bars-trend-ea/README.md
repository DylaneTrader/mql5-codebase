# Breakout Bars Trend EA

- **Catégorie** : Experts
- **Auteur** : [Serhii Ivanenko](https://www.mql5.com/en/users/rone)
- **Publié** : 2013-01-14T11:59Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1397
- **Fichiers** : `breakoutbarstrend_ea.mq5`

> The Expert Advisor based on the Breakout Bars Trend v2 indicator. In dependence of settings the entry is performed as in the trend reversal, so after missing the set number of false signals.

## Description

For the Expert Advisor work you need the [BreakoutBarsTrend\_v2](/en/code/1378) custom indicator (download in the MQL5/Indicators folder, and the given Expert Advisor is in the MQL5/Experts folder).

The meaning is in the following:

* the position opens in the trend reversal. If the "Number of false signals" parameter is equal to zero, the position opens on each reversal. If this parameter is more than zero, the position will be opened only if the current reversal trend preceded the set number of false signals.
* position closes either when trend changes its direction, or stop loss/take profit.

The signal is considered to be false if the distance in pips from close price of the first bar of the trend to the close price of the next trend is negative. The example of the false trend to sell (close[prev] - close[next] < 0, for the false trend to buy close[next] - close[prev] < 0):

![Sell false signal](https://c.mql5.com/18/259/falseSignal__1.png "Sell false signal")

**Parameters:**

* Reversal - reversal mode (in pips or percents)
* Delta - the minimum distance for trend change.
* Number of false signals - the positions will be opened only if the current signal has the set number of false signals. If the parameter is equal to zero, the position opens on each reversal.
* Besides the above parameters there are Stop-loss, Take-profit, Lot.

**Note!** If the reversal mode is in percentage, the parameters of Delta, Stop-loss and Take-profit also must be set in percentage. If the reversal is in pips, then Delta, Stop-loss and Take-profit also must be set in pips!

The testing results at EURUSD H1, 2012. Reversal in percentage, Delta = 0.3%, stop-loss and take profit are equal to 1%.

a) The entry on each reversal (Number of false signals is equal to 0)

![Every Signal](https://c.mql5.com/18/259/everySignal__1.png "Every Signal")

b) The same parameters, but the entry is after a series of false signals (Number of false signals is equal to 3)

![After three false signal](https://c.mql5.com/18/259/afterThreeFalseSignal__1.png "After three false signal")
