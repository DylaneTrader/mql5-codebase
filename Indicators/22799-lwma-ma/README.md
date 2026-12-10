# LWMA_MA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T12:59Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22799
- **Fichiers** : `LWMA_MA.mq5`

> Indicator LWMA/SMA ratio

## Description

LWMA/SMA ratio oscillator is a colored histogram defining the difference between two moving averages - a simple and a linear-weighted one.

It has one input parameter:

* **Period** - calculation period

Calculations:

DMA = (LWMA / SMA)-1.0

where:

LWMA - linear-weighted МА with a Period value  
SMA - simple МА with a Period value

![](https://c.mql5.com/18/289/LWMA_MA__1.png)
