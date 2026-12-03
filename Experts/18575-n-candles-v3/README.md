# N Candles v3

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-08-10T12:45Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18575
- **Fichiers** : `N_Candles_v3.mq5`

> The Expert Advisor searches for N identical candlesticks in a row. It buys on bullish candlesticks and sells on bearish ones.

## Description

The Expert Advisor searches for N identical candlesticks in a row. It buys on bullish candlesticks and sells on bearish ones. The CPositionInfo, CTrade and CSymbolInfo classes are used in the code.

Version 1: [N Candles](/en/code/18023 "N Сandles - expert for MetaTrader 5")

Version 2: [N Candles v2](/en/code/18219 "N Candles v2 - expert for MetaTrader 5")

New in version 3:

Inputs:

* N identical candles included in the desired series
* Lot
* Take Profit (pips)
* Stop Loss (pips)
* Trailing Stop ("0" -> not used)
* Trailing Step (used if trailing stop >0)
* Order magic
* Slippage

Example of search with N=3:

![N-_Candles_v3](https://c.mql5.com/18/281/N-_Candles_v3__1.png "N-_Candles_v3")
