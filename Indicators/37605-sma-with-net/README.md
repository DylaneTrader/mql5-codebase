# Sma with NET

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-12-21T14:19Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/37605
- **Fichiers** : `Sma_with_NET.mq5`

> Sma (Simple Moving Average) with NET (Noise Elimination Technology)

## Description

NET (Noise Elimination Technology) -  a sort of a rolling Kendall rank correlation coefficient -was introduced in one of the rsi indicators posted at this code base.

Now it is used to determine the "trend" of a simple moving average. As such, it is not same with the slope of SMA and do not be surprised that the slope and the trend color change are going to deviate sometimes

![](https://c.mql5.com/18/295/Capture_cb__52.png)

[![](https://c.mql5.com/18/295/Capture__117.png)](https://c.mql5.com/18/295/Capture__116.png "https://c.mql5.com/18/101/Capture__50.png")

**Recommendations:**

* You can use the color change of the indicator for possible trend changes
* some experimenting (especially with NET period) is advised prior to using this indicator for trading decisions
