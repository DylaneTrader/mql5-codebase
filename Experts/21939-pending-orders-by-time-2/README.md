# Pending orders by time 2

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2018-10-25T16:03Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21939
- **Fichiers** : `Pending_orders_by_time_2.mq5`

> The Expert Advisor sets pending Buy Stop and Sell Stop order at a specified time.

## Description

Modification of the [Pending orders by time](/en/code/19070) EA: now you can set either a permanent (**Lots** > 0 and **Risk** ==0) or dynamic lot (**Lots** == 0 and **Risk** > 0). Added trailing.

The Expert Advisor works with pending orders: it sets Buy Stop and Sell Stop at the specified time. Pending orders are set with the Stop Loss. The EA uses virtual Take Profit, i.e. it monitors open positions, and when the current position profit reaches Take Profit, the EA closes it by market.

Operation features:

* The Expert Advisor works on timeframe BELOW "H1".
* For example, if the Expert Advisor works on the M15 timeframe, the EA will place pending orders four times within one hour: at [hour]:00 minutes, at [hour]:15, at [hour]:30 and at [hour]:45.

Result on EURUSD, H30

![Pending orders by time 2](https://c.mql5.com/18/287/Pending_orders_by_time_2__1.png "Pending orders by time 2")
