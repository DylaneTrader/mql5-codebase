# N Candles v2

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-04-27T17:29Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18219
- **Fichiers** : `N_Candles_v2.mq5`

> We look for N identical candles in a row. If the found candles bull - we buy, if bear - we sell.

## Description

We look for N identical candles in a row. If the found candles bull — we buy if bear — we sell.

New in version 2: Take Profit, Stop Loss, Trailing.

Input parameters:

* N identical candles which go in a row
* Lot
* Take Profit (in pips)
* Stop Loss (in pips)
* Trailing Stop ("0" -> not trailing)
* Trailing Step (use if Trailing Stop >0)
* magic number
* slippage

Example of search, at N=3:

![N- candles v2](https://c.mql5.com/18/281/N-_candles_v2__1.png "N- candles v2")
