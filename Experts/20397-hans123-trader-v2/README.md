# Hans123_Trader v2

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2018-06-06T13:48Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20397
- **Fichiers** : `Hans123_Trader_v2.mq5`

> Pending Buy Stop and Sell Stop orders. The EA trades in the specified time period. Determines the highest and lowest prices in the specified range of bars. Position trailing.

## Description

A further development of the first version [Hans123\_Trader](/en/code/20149 "Hans123_Trader - Expert Advisor for MetaTrader 5").

The Expert Advisor places pending Buy Stop and Sell Stop orders. To place an order, the EA searches for the highest and lowest price within the given range of bars (set to 80 in this code). Buy Stop orders are placed at the highest price, Sell Stop orders are placed at the lowest one.

The lifetime of pending orders lasts until the end of the current day. Once any of the pending orders triggers, all other orders are deleted.

**Max pending orders** parameter has been added in the second version - it allows setting the maximum number of pending orders.
