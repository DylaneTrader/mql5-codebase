# TrendLord

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:15Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22515
- **Fichiers** : `TrendLord.mq5`

> Trend Lord indicator

## Description

Trend Lord trend-following indicator displays the current market trend in a separate window.

It has two configurable parameters:

* **Period** - calculation period
* **Applied price**

Calculation:

TrendLord = LWMA(MA, PeriodSQRT)

where:

PeriodSQRT = SQRT(Period)

MA - LWMA(Applied price, Period)

An upward trend is colored green, while a downward one is colored red. The flat movement is colored gray.

![](https://c.mql5.com/18/288/TrendLord__1.png)
