# ADX MACD Deev

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-02-07T09:07Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23595
- **Fichiers** : `ADX_MACD_Deev.mq5`

> An Expert Advisor based on indicators iADX (Average Directional Movement Index, ADX) and iMACD (Moving Average Convergence/Divergence, MACD)

## Description

**Idea by:** [Dmitry](/en/users/samael87 "Dmitry (Samael87)")

**mq5 code by:** [barabashkakvn](/en/users/barabashkakvn)

An EA based on technical indicators:

* iADX (Average Directional Movement Index, ADX) for the movement strength direction.
* iMACD (Moving Average Convergence/Divergence, MACD) for identifying the movement direction;

Transactions are made when the basic and signal MACD lines move upwards (for buying) and downwards (for selling). In this case, the indicators must be in the same direction at a certain number of bars: For ADX, it is **ADX: bars interval**; for MACD, it is **MACD: bars interval**.

In both cases, the main ADX line must move upwards and be above the value of 20 (**ADX: minimum**).

Closing a half of the position lot size (**Take half the profit**) and trailing have been realized.

Please note parameter **Take half the profit**. If you set **Take half the profit** for true, then the **Take Profit** of the position will not be placed (if even **Take Profit** is set for above zero). Instead, **Take Profit** will work as a step to take a half of the profit. The picture below demonstrates well how **Take half the profit** works:

![ADX MACD Deev](https://c.mql5.com/18/291/2018-12-10_14h26_37__1.png "ADX MACD Deev")

Taking a half of the profit works only once. Then the position will be closed by triggering the Stop Loss.
