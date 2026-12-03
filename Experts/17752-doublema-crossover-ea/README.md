# DoubleMA Crossover EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-22T16:24Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17752
- **Fichiers** : `DoubleMA_Crossover_EA.mq5`

> Trailing, pending orders. Signals of two indicators (Moving Average, MA). Trades only during a certain period of the day.

## Description

**Author of the idea** — [John Smith](/en/users/scriptor "John Smith (Scriptor)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

Trades only the following symbols:

* "AUDCAD"
* "AUDJPY"
* "AUDNZD"
* "AUDUSD"
* "CHFJPY"
* "EURAUD"
* "EURCAD"
* "EURCHF"
* "EURGBP"
* "EURJPY"
* "EURUSD"
* "GBPCHF"
* "GBPJPY"
* "GBPUSD"
* "NZDUSD"
* "USDCAD"
* "USDCHF"
* "USDJPY"

Trailing of open positions. Signals of two indicators (Moving Average, MA). Indicator parameters, such as "averaging period", "horizontal shift", "smoothing type" and "type of price" are available as inputs. Therefore, you can test the strategy using a wide range of parameters. The EA trades during a certain period a certain period of the day.‌ It works on every tick, but uses the indicator values on the bar with the "**Signal Candle**" index.

Symbol EURUSD, M5, period from 2016.01.01 to 2017.02.28, initial balance 3000:

![DoubleMA Crossover EA](https://c.mql5.com/18/280/DoubleMA_Crossover_EA__1.png "DoubleMA Crossover EA")
