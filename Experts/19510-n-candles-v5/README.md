# N Candles v5

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2018-01-22T09:56Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19510
- **Fichiers** : `N_Candles_v5.mq5`

> The Expert Advisor searches for N identical candlesticks in a row. It buys on bullish candlesticks and sells on bearish ones.

## Description

The Expert Advisor searches for N identical candlesticks in a row. It buys on bullish candlesticks and sells on bearish ones. The account type is taken into account, i.e. whether it is netting or hedging. The [CPositionInfo](/en/docs/standardlibrary/tradeclasses/cpositioninfo "MQL5 Reference → Standard Library → Trade Classes → CPositionInfo"), [CTrade](/en/docs/standardlibrary/tradeclasses/ctrade "MQL5 Reference → Standard Library → Trade Classes → CTrade"), [CSymbolInfo](/en/docs/standardlibrary/tradeclasses/csymbolinfo "MQL5 Reference → Standard Library → Trade Classes → CSymbolInfo") and [CAccountInfo](/en/docs/standardlibrary/tradeclasses/caccountinfo "MQL5 Reference → Standard Library → Trade Classes → CAccountInfo") trade classes are used in the code.

* Version 1: [N candles](/en/code/18023 "N Сandles - expert for MetaTrader 5").
* Version 2: [N Candles v2](/en/code/18219 "N Candles v2 - expert for MetaTrader 5").
* Version 3: [N Candles v3](/en/code/18575 "N Candles v3 - expert for MetaTrader 5").
* Version 4: [N Candles v4](/en/code/18609 "N Candles v4 - expert for MetaTrader 5").

New in version 5: the new "working time" parameter allows setting the trade beginning and end hours. The EA will only trade within "working time" and will do nothing the rest time.

### Input Parameters

* **N identical candles which go in a row** - the number of identical candlesticks in a row.
* **Lot** - position volume.
* **Take Profit**.
* **Stop Loss**.
* **Trailing Stop ("0" -> not trailing)**.
* **Trailing Step (use if Trailing Stop >0)**.
* **Max positions certain direction (only for hedging)** - the maximum number of positions (only for hedging accounts).
* **Max position volume (only for netting)** - the maximum volume of a position (only for netting accounts).
* **Use trade hours** - enable/disable the time filter.
* **Start hour** - trading start hour.
* **End hour** - trading end hour.
