# Probe

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-18T19:18Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22471
- **Fichiers** : `Probe.mq5`

> Working with pending Buy Stop and Sell Stop orders. The Expert Advisor is based on iCCI (Commodity Channel Index, CCI) indicator

## Description

**The author of the idea** - [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA works both on netting and hedging accounts. It works on every tick. In order to place pending orders (Buy stop and Sell stop), the EA analyzes iCCI indicator values on bars #0 and #1.

When a trading signal is activated, the EA sets a pending stop order with the **Lots** volume at the "**Indent from the price**" distance from the current price. If **Stop Loss** is not equal to zero, it is set immediately.

What to do with pending orders that were not triggered? If the current price moves from a pending order at 1.5 \* "**Indent from the price**", it is removed.

After a pending order is activated, a trailing may be applied to a position (unless **Trailing Stop** is equal to zero).

Sample test on EURUSD, M30:

![](https://c.mql5.com/18/288/2018-09-25_16h06_04__1.png)
