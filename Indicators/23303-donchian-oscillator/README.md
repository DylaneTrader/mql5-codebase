# Donchian_Oscillator

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:41Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23303
- **Fichiers** : `Donchian_Oscillator.mq5`

> The Donchian Oscillator indicator

## Description

Donchian Oscillator is an indicator of a ratio between the price and the Donchian channel. If the current Close price is above the Donchian channel, the indicator draws a histogram bar with a positive value equal to the distance from the price to the upper channel border. If the current Close price is below the Donchian channel, the indicator draws a histogram bar with a negative value equal to the distance from the lower channel border to the price.

It has one input parameter:

* **Period** - Donchian channel calculation period

Calculation:

* If Close > Max  
  Green histogram bar equal to Close - Max

* If Close < Min  
  Red histogram bar equal to Close - Min

where:

Max, Min - the highest High and the lowest Low within the Period range

![](https://c.mql5.com/18/290/Donchian_Oscillator__1.png)
