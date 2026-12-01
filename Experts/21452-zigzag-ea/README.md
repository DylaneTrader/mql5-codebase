# ZigZag EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-08-23T13:06Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21452
- **Fichiers** : `ZigZag_EA.mq5`

> Expert Advisor based on ZigZag indicator. Working with pending Buy Stop and Sell Stop orders.

## Description

**Author of the idea**: [Iurii Tokman](/en/users/satop "Iurii Tokman (satop)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA applies data from the ZigZag custom indicator. This indicator is used to define the channel. Buy Stop and Sell Stop pending orders are placed along the channel borders. After a pending order is activated, trailing can be enabled for a position. Stop loss and take profit values are specified in Fibo levels (0.0%, 23.6%, 38.2%, 50%, 61.8%, 100%, 161.8%, 261.8% and 423.6%).

![ZigZag EA](https://c.mql5.com/18/286/ZigZag_EA__2.png "ZigZag EA")

### Inputs

ZigZag settings:

* Depth;
* Deviation;
* Backstep.

EA operation time:

* Operation start, hours;
* Operation start, minutes;
* Operation stop, hours;
* Operation stop, minutes.

Channel and indent settings:

* Indent in points;
* Minimum channel size;
* Maximum channel size.

ММ settings:

* Lots;
* Risk.

EA settings:

* Stop loss in %;
* Take profit in %;
* Trailing Stop (in pips);
* Trailing Step (in pips);
* Show channel lines;
* magic number.

EURUSD,M15:

![ZigZag EA](https://c.mql5.com/18/286/ZigZag_EA__3.png "ZigZag EA")
