# Rsi(oma) on chart

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-28T11:07Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23920
- **Fichiers** : `Rsiyomak_uon_chartj.mq5`

> Rsi of average (rsioma) on chart version

## Description

**Theory :**

In a lot of cases it would help if we can see some oscillator on directly on chart, instead of seeing it in a separate window. There is a few methods for doing that. One is using a highest high / lowest low channel. This version is doing that and is displaying RSI (Relative Strength Index) that is using average instead of raw prices (the well known rsioma) directly on char. The averages that can be used are the usual :

* simple moving average (SMA)
* exponential moving average (EMA)
* smoothed moving average (SMMA)
* linear weighted moving average (LWMA)

**Usage :**

As any other Rsi(oma) is used. Some additional options are added (like 3 coloring modes) in order to help the usage of the indicator

![](https://c.mql5.com/18/291/cb__83.png)

**PS:** Rsi(oma) usually deserves a "big picture" example too. So here is this example

[![](https://c.mql5.com/18/291/example__35.png)](https://c.mql5.com/18/291/example__34.png "https://c.mql5.com/18/79/example__2.png")
