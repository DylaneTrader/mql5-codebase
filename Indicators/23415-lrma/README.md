# LRMA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T08:47Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23415
- **Fichiers** : `LRMA.mq5`

> Indicator Linear Regression MA

## Description

Indicator Linear Regression Moving Average represents the linear-regression moving average.

It has one input parameter:

* **Period** - calculation period

Calculations:

LRMA = 3.0 \* LWMA - 2.0 \* SMA

where:

LWMA - Linear Weighted Moving Average(Close, Period)

SMA - Simple Moving Average(Close, Period)

![](https://c.mql5.com/18/290/LRMA__1.png)
