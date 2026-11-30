# Yesterday Today

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2019-01-02T14:31Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23155
- **Fichiers** : `Yesterday_Today.mq5`

> Trading is based on the analysis of yesterday's OHLC with the current day value.

## Description

The EA compares yesterday's High and Low prices with the current day Close price. As soon as the current price breaks through yesterday's High or Low, immediately open a position. If Stop Loss and Take Profit are non-zero, appropriate positions will be set for the position.

The EA opens only one position at a time, therefore it is able to work both on hedging and netting accounts.

High breakout example:

![Yesterday Today](https://c.mql5.com/18/290/2018-11-09_11h29_31__1.png "Yesterday Today")
