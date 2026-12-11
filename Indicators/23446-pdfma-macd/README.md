# PdfMA MACD

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-29T11:52Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23446
- **Fichiers** : `PdfMA_MACD.mq5`

> Probability density function based MA MACD

## Description

**Theory :**

Probability density function based MA is a sort of weighted moving average that uses probability density function to calculate the weights. By it's nature it is similar to a lot of digital filters

**This version :**

It is made to be as simple as it gets and to be (as far as display is concerned) as similar to the built in, regular MACD. It is done so in order to allow simple comparison, testing and usage of this MACD to. The signal line is calculated as PdfMA too, so this is "all PdfMA" MACD indicator

**Usage :**

Same as normal MACD

![](https://c.mql5.com/18/290/cb__97.png)

**PS:**

Comparison of "regular" MACD (upper), this MACD using defaults (middle) and this MACD with variance set to 3 (lower). As you can see, increasing the variance, makes it smoother and still is faster than the regular MACD, hence some experimenting / playing with the variance can produce cleaner signals and less false signals

[![](https://c.mql5.com/18/290/example__39.png)](https://c.mql5.com/18/290/example__38.png "https://c.mql5.com/18/78/example.png")
