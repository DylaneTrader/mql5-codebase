# Constituents EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-18T19:11Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22595
- **Fichiers** : `Constituents_EA.mq5`

> At the specified hour, the Expert Advisor analyzes OHLC of the previous bar and sets pending orders

## Description

**The author of the idea**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA waits for a control bar having its open hour equal to **Start hour**. After that, the search for maximum and minimum prices from the current bar up to the **Search depth** bar is performed. Depending on **Order Type**, the EA places either pending Limit orders or pending Stop ones.

You can use trading sessions to select control bar time:

![](https://c.mql5.com/18/288/2018-10-04_12h59_21__1.png)

Pending orders can be removed in two cases:

1. The lifetime has come to an end (ORDER\_TIME\_DAY is used - the order will be valid only during the current trading day)
2. Any pending order has been activated - remaining pending orders are removed (the activation event is detected in OnTradeTransaction)
