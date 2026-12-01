# Support and Resistance Trader

- **Catégorie** : Experts
- **Auteur** : [QuantStrategies](https://www.mql5.com/en/users/quantstrategies)
- **Publié** : 2018-09-13T15:50Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22304
- **Fichiers** : `Technical_trader.mq5`

> Expert adviser scans past 500 closing bars and looks for common closing regions as entries.

## Description

The Expert Advisor scans past 500 closing bars and looks for common closing regions as entries. It then uses a simple cross of three moving averages of varied length as a signal for trend development. Once it views a trend developing based on the direction it will search for the closest resistance line and buy or sell when they get as close as 0.005. The strength of the resistance is defined by input: resistance=. This refers to the minimum number of times a bar has closed at the same price level over the past 500 bars. I found the optimal number for EURUSD is 15. This Expert Advisor has been trained for EURUSD, some of the features would need changing considerably to be trained for other pairs.

[![EURUSD Backtest Jan 2018-present](https://c.mql5.com/18/194/Screenshot_p21p__1.png "EURUSD Backtest Jan 2018-present")](https://c.mql5.com/18/194/Screenshot_921z__1.png "https://c.mql5.com/18/74/Screenshot_921z.png")
