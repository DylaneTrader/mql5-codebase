# ATR Dual

- **Catégorie** : Indicators
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2018-12-28T13:04Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22747
- **Fichiers** : `ATR_Dual.mq5`

> The indicator displays two indicators ATR with different averaging periods in a single window.

## Description

ATR Dual displays data from two indicators ATR with different averaging periods.

Averaging periods are set in parameters **ATR "Master" averaging period** and **ATR "Slave" averaging period**.

![ATR Dual](https://c.mql5.com/18/289/ATR_Dual__1.png "ATR Dual")

By default, **ATR "Master" averaging period**is 14 and displayed as a dotted line, while the **ATR "Slave" averaging period** is 1 and displayed as a histogram.

How to interpret the indicator data at the current bar: If histogram **"Slave"** has started approaching the **"Master"**line, it means that the volatility on the current bar differs strongly from the mean value over **ATR "Master" averaging period** periods.
