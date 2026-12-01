# Futures Portfolio Control Expiration

- **Catégorie** : Experts
- **Auteur** : [Sergey Chalyshev](https://www.mql5.com/en/users/serj_che)
- **Publié** : 2018-06-06T14:34Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20453
- **Fichiers** : `Futures_Portfolio_Control_Expiration.mq5`

> A portfolio EA for the MOEX FORTS market.

## Description

The Expert Advisor demonstrates the use of [functions](/ru/forum/95549#comment_2823650) from the [Current Next Futures](/en/code/19141 "Current Next Futures - script for MetaTrader 5") script, which enables automatic switch to a new futures before expiration. The EA opens a position of the appropriate volume on three instruments, which are specified in input parameters. Negative volume values are used for sell positions, positive ones are for buy positions. A few hours before the expiration of the futures (specified in **hours\_before\_expiration**), the EA closes the position and opens a new one on the new futures symbol.

### Input Values

* **Symbol1** - a short name of the first symbol;
* **Symbol2** - a short name of the second symbol;
* **Symbol3** - a short name of the third symbol;
* **Lot1** - volume for the first symbol;
* **Lot2** - volume for the second symbol;
* **Lot3** - volume for the third symbol;
* **hours\_before\_expiration** - how many hours before expiration the EA should switch to a new futures symbols.

![](https://c.mql5.com/18/283/TesterGraphReport__1.png)

![](https://c.mql5.com/18/283/TesterHistory__1.png)

Warning: The Expert Advisor has not been tested in real trading. It is designed for use in the Strategy Tester.
