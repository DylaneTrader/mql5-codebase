# Daydream

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T15:45Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22021
- **Fichiers** : `Daydream.mq5`

> Analyzing the price channel (iHighest, iLowest) for a certain period of bars.

## Description

**The author of the idea**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA searches for the minimum and maximum price for **Channel** bars starting with bar #1. If the Close price of bar #0 is less than the minimum price, open BUY position, if Close price of bar #0 exceeds the maximum price, open SELL.

Take profit (**Virtual Take Profit**) is virtual here - positions are closed at the market price when reaching a virtual take profit.

![](https://c.mql5.com/18/287/2018-08-21_14h11_15__1.png)

![](https://c.mql5.com/18/287/2018-08-21_14h13_06__1.png)
