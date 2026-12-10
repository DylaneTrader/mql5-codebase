# MACD of RSI adaptive EMA - with floating levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-10T14:06Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24097
- **Fichiers** : `MACD_of_RSI_adaptive_EMA_hflv.mq5`

> MACD of RSI adaptive EMA - with floating levels

## Description

**Theory :**

MACD is calculated, by original definition, as a difference of two EMAs : fast and slow EMA (Exponential Moving Average). This version is using RSI adaptive EMA for calculation and it is adding one thing that originally does not exist in the MACD (since it is an un-bound indicator) : a sort of over bought and over sold levels by using floating levels for that. You have a choice of 4 types of color changes for that :

* color change on macd slope change
* color change on macd to signal cross
* slope change on macd crossing on outer (OB/OS) crosses
* slope change on middle (floating zero) cross

**Usage :**

It can be used as any other MACD

![](https://c.mql5.com/18/291/cb__123.png)
