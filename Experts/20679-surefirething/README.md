# Surefirething

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:56Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20679
- **Fichiers** : `Surefirething_.mq5`

> Working with pending Buy Limit and Sell Limit orders. Trailing the positions is possible.

## Description

**Idea by**: [Scriptor](/ru/users/scriptor "Scriptor (Scriptor)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA places pending Buy Limit and Sell Limit orders. The conditions for placing pending orders are checked when a new bar appears, while the possibility to trail the positions is checked on each tick. As soon as any pending order triggers (this event is monitored in [OnTradeTransaction](/en/docs/basis/function/events#ontradetransaction "MQL5 Reference → Language Basics → Functions → Event Handling Functions → OnTradeTransaction")), the remaining pending orders will be removed. Every day, at 23:50, all pending orders are removed and all positions are closed, as well.

### Inputs

* **Lots** - volume of the pending order;
* **Stop Loss (in pips)** - Stop Loss ("0" means disabling the setting);
* **Take Profit (in pips)** - Take Profit ("0" means disabling the setting);
* **railing Stop (in pips)** - trailing ("0" means disabling the setting);
* **Trailing Step (in pips)** - trailing step;
* **magic number** - unique identifier for the EA.

Testing for all symbols on D1 from 2018.01.01 to 2018.05.08:

![Surefirething all symbols](https://c.mql5.com/18/284/Surefirething_all_symbols__1.png "Surefirething all symbols")
