# Tunnel gen4

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-28T13:11Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22659
- **Fichiers** : `Tunnel_gen4.mq5`

> Grid of market positions. Martingale.

## Description

**Idea by:** [Scriptor](/en/users/scriptor "Scriptor")

**Code mq5 by:** [barabashkakvn](/en/users/barabashkakvn)

**The EA works on hedge accounts ONLY!**

It works on each tick.

The EA works in a cyclic manner: The initial reference point is no open positions on the market. Trading starts with simultaneously opening opposite positions: BUY and SELL with the initial lot size of **Start Lots**. At the next step (as soon as the price passes the **Step**), we will open a double-lot-size position:

* If the price has passed the Step upwards, we will open Sell
* If the price has passed the Step downwards, we will open Buy

If the price passes one more Step, we will close everything and get a profit or loss, depending on where the price has gone:

![Tunnel gen4](https://c.mql5.com/18/289/Tunnel_gen4__1.png "Tunnel gen4")

This trading system is based on the assumption that the price would rather return than continue its trend.
