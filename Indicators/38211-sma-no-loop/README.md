# SMA(no loop)

- **Catégorie** : Indicators
- **Auteur** : [Navdeep Singh](https://www.mql5.com/en/users/puguforex)
- **Publié** : 2022-02-13T16:00Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/38211
- **Fichiers** : `SMA1no_loop0_0.mq5`

> Fast way to calculate Simple moving average.

## Description

Simple moving average is calculated by adding prices for last n periods and then dividing that sum by the period. This addition is often done with help of a loop. This loop within a loop implementation is okay for single instances but as the algorithms grow and multiple calculations need to be made, it can cost time and cause latency. Even the finest examples I have seen on code base use loop initially.

In this version, I am proposing a loop less method for calculating the Simple moving average.

![SMA(no loop)](https://c.mql5.com/18/295/Untitled_2__3.png "SMA(no loop)")
