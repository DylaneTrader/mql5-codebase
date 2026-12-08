# Second Bars

- **Catégorie** : Indicators
- **Auteur** : [Aleksandr Slavskii](https://www.mql5.com/en/users/s22aa)
- **Publié** : 2025-04-10T09:28Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/48962
- **Fichiers** : `SecondBars.mq5`

> The indicator draws an arbitrary second timeframe on the chart.

## Description

The indicator draws an arbitrary seconds timeframe on the chart.

In the settings:

Number of days-if you set too many days, it may take a long time to calculate.

Timeframe in seconds.

Choice to display bars or candlesticks.

![](https://c.mql5.com/18/161/SecondBars.gif)

I compared it with the charts of [the reference utility](/en/market/product/22928?source=Site+Profile), the indicator seems to draw candlesticks correctly.

You should understand that this is not a full-fledged seconds chart, but only an indicator.

You can't put other indicators on it. If you install other indicators, they will show the values of the chart timeframe, not the seconds chart.
