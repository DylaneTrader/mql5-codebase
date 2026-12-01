# Hans123_Trader

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-04-18T17:08Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20149
- **Fichiers** : `Hans123_Trader.mq5`

> Pending Buy Stop and Sell Stop orders. The EA trades in the specified time period. Determines the highest and lowest prices in the specified range of bars. Position trailing.

## Description

**The author of the idea**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)"), **the author of the MQL5 code**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor places pending Buy Stop and Sell Stop orders. To place an order, the EA searches for the highest and lowest price within the given range of bars (set to 80 in this code). Buy Stop orders are placed at the highest price, Sell Stop are placed at the lowest one.

The lifetime of pending orders lasts until the end of the current day. Once any of the pending orders triggers, all other orders are deleted.

An example of operation on EURUSD,M5:

![Hans123_Trader](https://c.mql5.com/18/283/Hans123_Trader__1.png "Hans123_Trader")

### Input Parameters

* **Lots** - the volume for pending orders
* **Stop Loss (in pips)** - Stop Loss value
* **Take Profit (in pips)** - Take Profit value
* **Trailing Stop (in pips)** - trailing value
* **Trailing Step (in pips)** - trailing step value
* **Start hour** - operation start hour
* **End hour** - operation end hour
