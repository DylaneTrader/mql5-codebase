# Spread Spike Histogram with Moving Average

- **Catégorie** : Indicators
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-12-03T09:07Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80432
- **Fichiers** : `SpreadSpikeHistogram.mq5`

> Separate window indicator that draws the spread of every bar as a histogram with its moving average and colors the bars where the spread is far above normal or above a fixed ceiling.

## Description

The indicator draws the spread of every bar in points as a histogram in a separate window. For the history it uses the bar spread stored in the price data, and for the current bar it uses the live spread of the symbol. A blue line shows the simple average of the spread over the previous bars.

A bar is colored red when its spread is greater than the average multiplied by a factor, or greater than a fixed ceiling in points. In this way it is easy to see the hours when the spread usually widens, for example around the daily rollover, and to avoid placing orders at those times. An optional alert is given once per bar when the current bar becomes a spike.

![](https://c.mql5.com/18/563/cb6_SpreadSpikeHistogram.png)

Fig. 1. The indicator on a GBPJPY H1 chart; the red bars are the rollover hours

### Input parameters

* **InpAvgPeriod** - number of previous bars used for the spread average.
* **InpSpikeFactor** - a bar is a spike when its spread is greater than the average multiplied by this factor; the value must be greater than 1.
* **InpCeiling** - fixed spread ceiling in points; a bar with a larger spread is also a spike; 0 turns the ceiling off.
* **InpAlert** - show an alert when the current bar becomes a spike.

### Notes

The bar spread in the history depends on what the broker stores, which is usually the smallest spread of the bar. The real spread inside a bar can be wider, so the histogram shows the typical pattern of the spread rather than every short widening.
