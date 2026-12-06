# Confirmed Swing Pivots with Trend MA

- **Catégorie** : Indicators
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-11-16T01:53Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79604
- **Fichiers** : `FXEA_Pivot_Trend.mq5`

> Marks swing highs and lows that are confirmed by a fixed number of bars on both sides and plots a simple moving average for trend context.

## Description

The indicator marks swing highs and swing lows with dots and plots a simple moving average of the close. A bar is a swing high when its high is strictly above the highs of ZZDepth bars on each side of it, and a swing low when its low is strictly below the lows of ZZDepth bars on each side. If a bar meets both conditions, it is marked as a swing high.

A pivot needs ZZDepth bars on its right side, so the dot appears ZZDepth bars after the extreme and is placed back on the pivot bar itself. The newest of these bars is the one still forming, so the most recent dot is final only after that bar has closed. After that the dot is not moved or removed. The method is a symmetric window test and not the standard ZigZag algorithm, so there is no deviation or backstep parameter.

The moving average is a simple MA of close prices with the period MA\_Period. It gives the direction of the larger move, and the pivots show the most recent confirmed highs and lows around it. A larger ZZDepth leaves fewer, more significant pivots and delays their confirmation; a smaller value marks more pivots and confirms them sooner.

**Input parameters**

* **ZZDepth** - number of bars on each side of a pivot that must not exceed it (default 12).
* **MA\_Period** - period of the simple moving average (default 50).

Buffers: 0 - moving average, 1 - pivot price (0 where there is no pivot). The indicator does not place or manage trades.

![](https://c.mql5.com/18/561/pivot_trend.png)

Confirmed swing pivots and trend moving average on EURUSD H1
