# Precipice MartIn

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T09:56Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19514
- **Fichiers** : `Precipice_MartIn.mq5`

> A trading strategy using the Martingale system.

## Description

**The author of the idea**: [Gladiator](/en/users/maximus_genuine "Gladiator (Maximus_genuine)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

Martingale is used. The EA trades either only BUY or only SELL direction.

The best results are obtained during separate trading (either Buy or Sell). Only Buy trades are allowed in the below example:

![Precipice MartIn USDJPY M10 Only BUY Martin 1.6](https://c.mql5.com/18/282/Precipice_MartIn_USDJPY_M10_Only_BUY_Martin_1_6__1.png "Precipice MartIn USDJPY M10 Only BUY Martin 1.6")

Fig. 1. Precipice MartIn USDJPY M10 Only BUY Martin 1.6.png

![Precipice MartIn USDJPY M10 Only BUY Martin 3.0](https://c.mql5.com/18/282/Precipice_MartIn_USDJPY_M10_Only_BUY_Martin_3_0__1.png "Precipice MartIn USDJPY M10 Only BUY Martin 3.0")

Fig. 2. Precipice MartIn USDJPY M10 Only BUY Martin 3.0

### Input Parameters

* **Use Buy** - allowing Buy trades;
* **SL/TP Buy** - both the stop loss and take profit of Buy positions;
* **Use Sell** - allowing Sell trades;
* **SL/TP Sell** - both the stop loss and take profit of Sell positions;
* **Use Martin** - allowing the position lot increase;
* **Martin Coefficient** - multiplier for losing trades;
* **magic number** - Expert Advisor identifier.
