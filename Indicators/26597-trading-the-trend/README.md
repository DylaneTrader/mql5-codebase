# Trading the trend

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-09-11T17:06Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/26597
- **Fichiers** : `Trading_the_trend.mq5`

> Trading the trend

## Description

This indicator was already published, but in these times of perpetual complaints that the terminal (mt5 or mt4 does not matter) is slow, this one is one more in the "need for speed" series. It reminds of ye olde saying : "Whatever can be done in 1 second on Cray can be done in 1 second on Spectrum". Well not exactly, but the essence is very close to correct

This one is based on "Trading the Trend" article by Andrew Abraham published in TASC and has optimized critical parts that could cause slowdown (especially when called using iCustom() calls - that is one of the reasons why the display type is not adjusted automatically but from the parameters).

![](https://c.mql5.com/18/292/example__200.png)

[![](https://c.mql5.com/18/292/example_2__7.png)](https://c.mql5.com/18/292/example_2__6.png "https://c.mql5.com/18/85/example_2.png")
