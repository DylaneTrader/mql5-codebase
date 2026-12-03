# New Random

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-11-03T12:24Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18886
- **Fichiers** : `New_Random.mq5`

> Trading based on a random number generator or in one of the following sequences: BUY - SELL - BUY or SELL - BUY - SELL.

## Description

Trading based on a random number generator or in one of the following sequences: BUY - SELL - BUY or SELL - BUY - SELL.

![New Random](https://c.mql5.com/18/281/New_Random__2.png "New Random")

At first glance it may seem that the sequences "BUY - SELL - BUY" and "SELL - BUY- SELL" are the same. But here the following interesting point is taken into account: does the type of the first opened position matter? By selecting **Sequence BUY - SELL - BUY** or **Sequence SELL - BUY - SELL**, we can check and compare the results of when the first position opened at the same time is BUY or SELL.

### Input Parameters

* **Random type** - the type of random position opening.
* **Minimal lots count** - minimum lot value (position volume).
* **Stop Loss (in pips)** - Stop Loss value.
* **Take Profit (in pips)** - Take Profit value.
