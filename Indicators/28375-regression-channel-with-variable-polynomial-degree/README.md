# Regression Channel with variable polynomial degree

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2020-03-22T17:03Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/28375
- **Fichiers** : `i-Regr-2_0.mq5`, `i-Regr-2_10.mq5`, `i-Regr.mq5`

> Regression Channel with variable polynomial degree - indicator for MetaTrader 5.

## Description

07.07.2022  
V.2.10

* added extrapolation

---

17.04.2020  
Updated the indicator to the version 2.0.

Changes:

* greatly improved calculation accuracy,
* added trend colors

[![2.0 vs 1.2](https://c.mql5.com/18/293/GBPUSDM5__3.png "2.0 vs 1.2")](https://c.mql5.com/18/293/GBPUSDM5__2.png "https://c.mql5.com/18/90/GBPUSDM5.png")

---

V1.2  
A quick port for MT5.

**Real authors:****original by Boris: [https://www.mql5.com/en/code/8417](/en/code/8417)****V1.1 by graziani: [https://www.mql5.com/en/code/11749](/en/code/11749)**

* **i-Regr:** Polynomial Regression Channel consists of two parallel lines, equidistant up and down from the line of polynomial regression trend. The distance between frame of the channel and regression line equals to the value of maximum close price deviation from the regression line.
* **e-Regr:** (work in progress) MetaTrader Expert Advisor e-Regr based on Regression Channel MetaTrader Indicator. Trade signals: If price lower than under line - Buy, If price bigger than upper line - Sell, TakeProfit by average line.

![](https://c.mql5.com/18/293/image__8.png)

Screenshot an hour later:

![](https://c.mql5.com/18/293/image__9.png)

The indicator is a great tool to talk about statistics of historical data.

The right edge history (blue lines) is not that convincing:

![](https://c.mql5.com/18/293/image__14.png)
