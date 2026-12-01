# GreenTrade

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T09:53Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19469
- **Fichiers** : `GreenTrade.mq5`

> The Expert Advisor trades based on iMA and iRSI signals. Values of iMA on four bars are compared. Indices of these bars can be optimized.

## Description

**Author of the idea**: [Andrey](/en/users/aleek "Andrey (ALeek)"), **author of the mq5 code**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor trades based on [iMA](/en/docs/indicators/ima "MQL5 Reference → Technical Indicators → iMA") and [iRSI](/en/docs/indicators/irsi "MQL5 Reference → Technical Indicators → iRSI") signals. Values of iMA on four bars are compared. Indices of these bars can be optimized. The bar index is specified as a shift from the previous one:

![GreenTrade indices](https://c.mql5.com/18/282/GreenTrade_indices__1.png "GreenTrade indices")

There are two levels for the iRSI indicator:

* "buy level" - if RSI is equal to or greater than this level, it is a Buy signal;
* "sell level" - if RSI is equal to or lower than this level, it is a Sell signal.

### Input Parameters

* **MA: averaging period** - averaging period for iMA;
* **Index of the bar #0**
* **Index of the bar #1 (shift from bar #0)**
* **Index of the bar #2 (shift from bar #1)**
* **Index of the bar #3 (shift from bar #2)**
* **RSI: averaging period**
* **RSI buy level**
* **RSI sell level**
* **Lots** - position volume;
* **Stop Loss**
* **Take Profit**
* **Trailing Stop**
* **Trailing Step**
* **Max position** - the maximum number of open positions;
* **magic number** - Expert Advisor identifier.

EURUSD,M5:

![GreenTrade EURUSD M5](https://c.mql5.com/18/282/GreenTrade_EURUSD_M5__1.png "GreenTrade EURUSD M5")
