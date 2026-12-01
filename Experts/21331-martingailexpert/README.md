# MartingailExpert

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-07-13T16:03Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21331
- **Fichiers** : `MartingailExpert.mq5`

> The EA uses Martingale. Initial entry by indicator iStochastic (Stochastic Oscillator).

## Description

**Idea by**: [Mikhail](/en/users/michei "Mikhail (michei)")

**MQL5 code by**: [barabashkakvn](/en/users/barabashkakvn).

A simple Martingale. If no positions are opened, the entry is by indicator iStochastic (Stochastic Oscillator).

Inputs

* **Lots** - initial lot size to open a position
* **Multiplicator** - lot size increasing factor
* **Step** (in pips) - step
* **Profit factor** (in pips) - profit level
* Stochastic: K-period (number of bars for calculations)
* Stochastic: D-period (period of first smoothing)
* Stochastic: final smoothing
* Stochastic: type of smoothing
* Stochastic: calculation method
* **Stochastic: BUY level** - indicator level to open a BUY position
* **Stochastic: SELL level** - indicator level to open a SELL position
* **magic number** - a unique identifier of your positions

EURUSD,M30

![MartingailExpert](https://c.mql5.com/18/286/MartingailExpert__1.png "MartingailExpert")
