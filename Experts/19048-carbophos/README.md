# Carbophos

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-11-03T12:31Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19048
- **Fichiers** : `Carbophos.mq5`

> The Expert Advisor sets a grid of pending Sell Limit and Buy Limit orders.

## Description

**Author of the idea**: [Evgeny](/en/users/z_e_e_d "Evgeny (z_e_e_d)"), **mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor sets a grid of pending orders above and below the current price.

The EA algorithm is as follows: if there are no pending orders and no positions, the EA sets five pending Sell Limit and five pending Buy Limit orders. Then the EA monitors the market: if profit reaches the "Profit target" value or loss reaches "Maximum loss", all open positions are closed and remaining pending orders are deleted.

### Input Parameters

* **Profit target (in money)** - the target profit value; when it is reached, all positions will be closed.
* **Maximum loss (in money)** - the maximum allowable loss; when it is reached, all positions are closed.
* **Step (in pips)** - distance between pending orders.
* **Lot** - volume of orders.
