# Adaptive Moving Average - AMA - with filter, histogram version

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-20T09:30Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23757
- **Fichiers** : `AMA_qfiltered_-_histo8.mq5`

> Adaptive Moving Average - AMA - with filter, histogram version

## Description

**Theory :**

> > In “Adaptive Moving Averages” in this issue, author Vitali Apirine introduces an adaptive moving average (AMA) technique based on Perry Kaufman’s KAMA (Kaufman adaptive moving average). His update to the original KAMA allows the new method to account for the location of the close relative to the high–low range. The author describes a trading system that combines the AMA and KAMA, suggesting that the combination may reduce the number of whipsaws relative to using either moving average by itself.

The indicator is coded exactly as it is described by Vitali Apirine (including the usage of high and low prices for adapting). But in order to make it easier to use it in a "classical way" (ie: using some sorts of signals that we can get from it), this version has additional filter to make the slope change color changes less frequent and thus to make false signals appear in fewer occasions. That is then coded into a histogram version of the indicator that shows the state of the estimated trend

**Usage :**

You can use the color change of this indicator as signal

![](https://c.mql5.com/18/291/cb__49.png)
