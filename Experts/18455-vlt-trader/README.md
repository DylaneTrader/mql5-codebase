# VLT_TRADER

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-08-10T10:58Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18455
- **Fichiers** : `VLT_TRADER.mq5`

> The trading system is based on volatility compression

## Description

**Author of the idea**: [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)").

**MQL5 code author**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The trading system is based on volatility compression. An entry signal is generated when the market forms a smallest candlestick over a certain number of bars.

**Entry Signal Generation Rules**

- When a new candlestick emerges, "***Count candles***" bars are counted starting with the last one, and the lowest candlestick size (High - Low) is determined.

- If the first bar is the smallest one, the following orders are placed:

* a pending BuyStop order: Bar 1 High price + 10 points
* a pending SellStop order: Bar 1 Low price + 10 points

Before placing a pending BuyStop order, older BuyStop orders are deleted. The same is done for SellStop orders.

![VLT_TRADER](https://c.mql5.com/18/281/VLT_TRADER__1.png "VLT_TRADER")
