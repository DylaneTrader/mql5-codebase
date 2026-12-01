# Ambush

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-03-01T11:55Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19936
- **Fichiers** : `Ambush.mq5`

> The Expert Advisor uses Buy Stop and Sell Stop orders to trade news and large price movements.

## Description

**The author of the idea**: [Igor](/en/users/zuzabush "Igor (Zuzabush)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor places pending Buy Stop and Sell Stop orders at a distance of **Initial indentation**. The **Max spread** parameters is also taken into account: if the current spread exceeds **Max spread**, the pending orders will not be placed. After that pending orders are constantly modified (using **Trailing Stop** with **Trailing Step**), expecting the order to trigger at a sudden sharp price movement. Pending orders are modified every **Pause** seconds.

Positions are controlled by **Equity profit** and **Equity loss** levels. Once profit reaches **Equity profit**, all positions are closed to fix the profit. If loss reaches **Equity loss**, all positions are closed and loss is fixed.

Results from 2018.01.08 to 2018.02.05 at the M1 timeframe:

![Ambush EURUSD,M1](https://c.mql5.com/18/283/Ambush_EURUSDuM1__1.png "Ambush EURUSD,M1")
