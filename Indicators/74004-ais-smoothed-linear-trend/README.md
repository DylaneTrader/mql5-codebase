# AIS Smoothed Linear Trend

- **Catégorie** : Indicators
- **Auteur** : [Aleksej Poljakov](https://www.mql5.com/en/users/aleksej1966)
- **Publié** : 2026-07-15T14:34Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/74004
- **Fichiers** : `AIS_Smoothed_Linear_Trend.mq5`

> This indicator displays the smoothed value of the linear trend

## Description

One of the main drawbacks of the simple moving average (SMA) is that it lags behind market trends. To reduce this lag, the average rate of price movement can be taken into account. The proposed indicator incorporates three different algorithms for measuring price. The central velocity provides a smoother value.

![](https://c.mql5.com/18/180/EURUSDH1.png)

Forward velocity is measured relative to the current bar. This makes the indicator more sensitive to recent price changes.

![](https://c.mql5.com/18/180/EURUSDH2.png)

Backward velocity is measured relative to the initial bar, which allows the history of price movements to be taken into account.

![](https://c.mql5.com/18/180/EURUSDH3.png)

Using any of the three options reduces lag. As a result, this indicator can be used as a replacement for the standard SMA.

Indicator parameters:

* ***Type*** – a parameter allowing you to select the type of velocity measurement.
* ***iPeriod*** – the indicator’s period.
