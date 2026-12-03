# BIG DOG

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T09:54Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17250
- **Fichiers** : `BIG_DOG.mq5`

> The EA places pending stop orders BUY_STOP and SELL_STOP.

## Description

The EA places pending stop orders BUY\_STOP and SELL\_STOP.

Recommended timeframe — M15.

**Author of the idea** — [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

Trading rules:

* Find the maximum price value in the interval between 14 and 16 hours terminal time and place a pending Buy stop order at this level. Find the minimum price value in the interval between 14 and 16 hours terminal time and place a pending Sell stop order at this level.
* The distance between the maximum and minimum should be no more than 50 points, otherwise the orders should not be placed.
* Take Profit is 30 points.
* Stop Loss is set at the price level of the opposite trade. Untriggered orders are deleted at the end of the day.

[![](https://c.mql5.com/18/280/1_4_small__2.gif)](https://c.mql5.com/18/280/1_4__2.gif "https://c.mql5.com/18/56/1_4__1.gif")
