# Volume weighted awesome oscillator

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-05T18:23Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23078
- **Fichiers** : `Volume_weighted_awesome_oscillator.mq5`

> Volume weighted awesome oscillator

## Description

**Theory:**

Bill Williams's Awesome Oscillator Technical Indicator (AO) is a 34-period simple moving average, plotted through the bars midpoints (H+L)/2, which is subtracted from the 5-period simple moving average, built across the bars midpoints (H+L)/2. It shows us quite clearly what’s happening to the market driving force at the present moment.

**This version:**

It is using volume weighted moving average instead of using SMA (Simple Moving Average). That way it becomes more responsive to volume (volatility) changes during the day.

**Usage:**

You can use color changes (mainly on zero cross) for trend change signals.

![](https://c.mql5.com/18/290/cb__84.png)
