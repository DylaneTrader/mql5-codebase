# RndTrade

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-03-01T11:54Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19931
- **Fichiers** : `RndTrade.mq5`

> Opening positions randomly after a certain time interval.

## Description

**The author of the idea**: [Oleksandr](/en/users/fduch "Oleksandr (Fduch)"), **the author of the MQL5 code**: [barabashkakvn](/en/users/barabashkakvn).

The EA opens and closes positions with a minimum lot every **Interval of opening and closing positions** minutes. The position type is determined as follows:

* If the random number generator produces a number less than 32767/2, then a BUY position is opened;
* Otherwise, a SELL position is opened.

The previous position is closed before determining the type of the next position.

![RndTrade EURUSD](https://c.mql5.com/18/283/RndTrade_EURUSD__1.png "RndTrade EURUSD")

![RndTrade USDCAD](https://c.mql5.com/18/283/RndTrade_USDCAD__1.png "RndTrade USDCAD")
