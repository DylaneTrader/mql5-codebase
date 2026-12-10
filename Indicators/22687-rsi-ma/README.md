# RSI_MA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22687
- **Fichiers** : `RSI_MA.mq5`

> Indicator RSI MA

## Description

Oscillating indicator RSI MA is a simple smoothed RSI

It has four adjustable parameters:

* **RSI period** - RSI calculation period
* **RSI applied price** - RSI applied price
* **Smoothing period** - smoothing period
* **Smoothing method** - smoothing method

Calculations:

RSIMA = MA(RSI, Smoothing period, Smoothing method)

where

RSI = RSI(RSI applied price, RSI period)

![](https://c.mql5.com/18/289/RSI_MA__1.png)
