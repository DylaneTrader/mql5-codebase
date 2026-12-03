# N Candles v4

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-08-10T12:47Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18609
- **Fichiers** : `N_Candles_v4.mq5`

> The Expert Advisor searches for N identical candlesticks in a row. It buys on bullish candlesticks and sells on bearish ones. The account type is taken into account, i.e. whether it is netting or hedging.

## Description

The Expert Advisor searches for N identical candlesticks in a row. It buys on bullish candlesticks and sells on bearish ones. The account type is taken into account, i.e. whether it is netting or hedging. The CPositionInfo, CTrade and CSymbolInfo classes are used in the code.

Version 1: [N Candles](/en/code/18023 "N Сandles - expert for MetaTrader 5").

Version 2: [N Candles v2](/en/code/18219 "N Candles v2 - expert for MetaTrader 5").

Version 3: [N Candles v3](/en/code/18575 "N Candles v3 - expert for MetaTrader 5").

New in version 4: on netting accounts, the "maximum position volume" parameter is used instead of "maximum number of items".

### Inputs

* N identical candles in a row.
* Lot.
* Take Profit (pips).
* Stop Loss (pips).
* Trailing Stop ("0" -> not used).
* Trailing Step (if trailing stop >0).
* Max positions certain direction (only for the hedging mode).
* Max position volume (only for the netting mode).
* Magic.
* Slippage.

An example of EA operation on a netting account:

![N-_Candles_v4 Si-9.17](https://c.mql5.com/18/281/N-_Candles_v4_Si-9_17__1.png "N-_Candles_v4 Si-9.17")
