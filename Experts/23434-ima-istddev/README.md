# iMA iStdDev

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-02-07T08:49Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23434
- **Fichiers** : `iMA_iStdDev.mq5`

> A trading system based on two indicators iMA (Moving Average) and one indicator iStdDev (Standard Deviation, StdDev)

## Description

**Idea by:** [Sergey Deev](/en/users/work2it "Sergey Deev (work2it)")

**mq5 code by:** [barabashkakvn](/en/users/barabashkakvn)

The EA trades on two indicators iMA (Moving Average) and one indicator iStdDev (Standard Deviation, StdDev). It does not involve Stop Loss, Take Profit, or Trailing Stop. Positions are closed as soon as the opposite signal is received.

A sample Sell deal. Conditions:

1) Fast iMA (**MA Fast**) is below the slow iMA (**MA Normal**);

2) The preceding candle is bearish and closed below the fast iMA (**MA Fast**); and

3) Indicator iStdDev moves upwards and exceeds the pre-defined level.

![iMA iStdDev](https://c.mql5.com/18/290/2018-11-28_17h01_21__1.png "iMA iStdDev")

Positions may be opened in one direction without limitations. However, in case of receiving an opposite signal, those positions will be closed.
