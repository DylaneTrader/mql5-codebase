# Fraktrak xonax

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-02-07T08:48Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23421
- **Fichiers** : `Fraktrak_xonax.mq5`

> A trading system based on breaking through iFractals

## Description

**Idea by:** [Bakhytzhan Abzalbekov](/en/users/matrix7 "Bakhytzhan Abzalbekov (matrix7)")

**mq5 code by:** [barabashkakvn](/en/users/barabashkakvn)

**ATTENTION: It is recommended to run this EA on hedge accounts ONLY! The EA can open BUY and SELL positions at the same time!**

An EA based on indicator iFractals. Its basic idea is breaking through the fractal.

For parameter **Reverse** equalling to ***false***, the EA generates signals:

* When breaking through the fractal upwards, Fractals Up, a BUY position will be opened
* When breaking through the fractal downwards, Fractals Down, a SELL position will be opened.

the total number of positions is unlimited.

For parameter **Close opposite** equalling ***true***, before opening a position all opposite positions will be closed first. For parameter **Close opposite** equalling ***false***, then the EA can hold both BUY and SELL positions in the market at the same time.

![Fraktrak xonax](https://c.mql5.com/18/290/2018-11-28_10h24_35__1.png "Fraktrak xonax")
