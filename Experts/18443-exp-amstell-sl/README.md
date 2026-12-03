# exp_Amstell-SL

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-08-10T10:52Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18443
- **Fichiers** : `exp_Amstell-SL.mq5`

> The EA buys if the open price of the last position is higher than the current price.

## Description

**Author of the idea**: [Iurii Tokman](/en/users/satop "Iurii Tokman (satop)").

**MQL5 code author**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

Trades without setting Take Profit and Stop Loss levels (these levels are calculated virtually).

**Buying**:

* if there are no BUY positions
* if there are BUY positions, and the open price of the last position is higher than the current price by Distance.

**Selling**: if opposite.

![exp_Amstell-SL](https://c.mql5.com/18/281/exp_Amstell-SL__2.png "exp_Amstell-SL")
