# 10 pips

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:18Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17039
- **Fichiers** : `10_pips.mq5`

> Pipsing EA. Indicators are not used.

## Description

**Author of the idea** — [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

Pipsing EA. Take Profit is set at 10 pips. Different Stop Loss and Take Profit levels are provided for Buy and Sell orders.

The peculiarity of the strategy is the lack of indicators use.

The algorithm of trading strategy:

1. Open the Daily chart of the EURUSD pair, lots 0.1.
2. When a new candle (bar) forms open two deals simultaneously (buy and sell) with take profit at 10 points.
3. TrailingStop and StopLoss should be set at 50 points.
4. If one of the trades is closed, an additional position should be opened in the direction of the remaining one.

**Exit** from trades should be performed by stop loss or take profit in all cases.
