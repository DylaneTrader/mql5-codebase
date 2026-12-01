# e-News-Lucky

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:35Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20637
- **Fichiers** : `e-News-Lucky.mq5`

> The Expert Advisor places pending Buy Stop and Sell Stop orders. If orders execute, the trailing stop is run for the positions.

## Description

**Idea by**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

Working with pending Buy Stop and Sell Stop orders. Pending orders are placed and removed at a specified time (**Time of order placement** and **Time of order removal**, respectively), the time being considered as hours and minutes only in the parameters. As soon as any of the pending orders triggers (the triggering moment is monitored in [OnTradeTransaction](/en/docs/basis/function/events#ontradetransaction "MQL5 Reference → Language Basics → Functions → Event Handling Functions → OnTradeTransaction")), the remaining pending order will be removed.

### Inputs

* **Lots** - the volume of the pending order to be placed;
* **Stop Loss (in pips)** - Stop Loss;
* **Take Profit (in pips)** - Take Profit;
* **Trailing Stop (in pips)** - trailing;
* **Trailing Step** (in pips) - trailing step;
* **Time of order placement (use only hh:mm !!!)** - time, at which pending orders must be placed;
* **Time of order removal (use only hh:mm !!!)** - time, at which the pending orders must be removed (positions are closed at the same time);
* **Distance from market** - distance from the current prices, at which pending orders are placed;
* **magic number** - unique identifier for the EA.

Test example on GBPUSD,H1

![e-News-Lucky GBPUSD H1](https://c.mql5.com/18/284/e-News-Lucky_GBPUSD_H1__1.png "e-News-Lucky GBPUSD H1")
