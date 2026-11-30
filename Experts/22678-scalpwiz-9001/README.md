# ScalpWiz 9001

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-28T13:11Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22678
- **Fichiers** : `ScalpWiz_9001.mq5`

> An EA based on indicator iBands (Bollinger Bands, BB). It places pending Stop orders.

## Description

**Idea by:** [Marc Boggs](/en/users/marcboggs "Marc Boggs (marcboggs)")

**Code mq5 by:** [barabashkakvn](/en/users/barabashkakvn)

**The EA works on hedge accounts ONLY!**

In the EA, classes [CPositionInfo](/en/docs/standardlibrary/tradeclasses/cpositioninfo), [CTrade](/en/docs/standardlibrary/tradeclasses/ctrade), [CSymbolInfo](/en/docs/standardlibrary/tradeclasses/csymbolinfo), [CAccountInfo](/en/docs/standardlibrary/tradeclasses/caccountinfo), [COrderInfo](/en/docs/standardlibrary/tradeclasses/corderinfo), and [CArrayObj](/en/docs/standardlibrary/datastructures/carrayobj) were used.

Four levels, i.e., the spaces for placing pending orders, can be specified in input parameters. The sizes of the spaces follows the logic below:

**Level #0** < **Level #1** < **Level #2** < **Level #3**

The EA permanently monitors the situation, i.e., it works on each tick, as soon as the price breaks through one of the lines of indicator iBands (Bollinger Bands, BB) at the distance of **Level #3**. As soon as such breakthrough is found, pending orders will be placed. In the picture below, you can see a sample situation where the breakthrough of the upper line is found: Four Sell stop orders were placed

![](https://c.mql5.com/18/289/2018-10-10_16h04_02__1.png)

Accordingly, as soon as the lower line is broken through, pending Buy stop orders will be placed.

For each pending order, **Pending Stop orders expiration time** (in minutes) is set. You can specify both permanent and dynamic (in risk percents) lot sizes. Lot type is specified in **Money management**.

Parameters, such as **Stop Loss**, **Take Profit**, and **Trailing Stop**, can be disabled. To do so, you just have to assign the value of 0.0 to the parameter.

A sample start on EURUSD,H1

![](https://c.mql5.com/18/289/2018-10-10_17h18_58__1.png)

and on USDJPY,H1

![](https://c.mql5.com/18/289/2018-10-10_17h20_46__1.png)
