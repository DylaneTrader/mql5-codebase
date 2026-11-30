# Little EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T18:24Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22314
- **Fichiers** : `Little_EA.mq5`

> The Expert Advisor based on iMA (Moving Average, MA) and OHLC

## Description

**The author of the idea** - [Musa Esmagambetov](/en/users/yellow "Musa Esmagambetov (yellow)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA only operates when a new bar appears. No stop loss, no take profit, no trailing. The only limitation is the number of open positions in each direction - **Maximu****m positions** parameter.

The EA compares iMA (Moving Average, MA) value on bar #0 and Open and Close prices on **OHLC current bar**.

The size of the opened position can be either constant (**Money management** is equal to "Constant lot"), or dynamic (**Money management** is equal to "Risk in percent for a deal").

For USDJPY M5, the best result:

![](https://c.mql5.com/18/288/2018-09-14_14h32_40__1.png)
