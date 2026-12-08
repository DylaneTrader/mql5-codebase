# BMA or Band Moving Average MT5

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2025-01-30T02:29Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/55357
- **Fichiers** : `BMA.mq5`

> BMA MetaTrader indicator or Band Moving Average was created by using the original moving average indicator and the idea from one of the site's visitors. The indicator displays itself in the form of three lines: the central one is the standard MT4/MT5 moving average (which can be simple, exponential or weighted), the upper line is the same as the central one but lifted up by 2% (by default), the lower line is the same as the central one but pushed down by 2%. Those two additional lines serve as the support and resistance levels. The indicator is available for both MT4 and MT5.

## Description

**BMA MetaTrader indicator** or Band Moving Average — was created by using the original moving average indicator and the idea from one of the site's visitors. The indicator displays itself in the form of three lines: the central one is the standard MT4/MT5 moving average (which can be simple, exponential or weighted), the upper line is the same as the central one but lifted up by 2% (by default), the lower line is the same as the central one but pushed down by 2%. Those two additional lines serve as the support and resistance levels. The indicator is available for both MT4 and MT5.

## Input parameters

* **MA\_Period** (default = 49) — the period of the standard moving average (central line).
* **MA\_Shift** (default = 0) — horizontal shift for all lines on the chart.
* **MA\_Method** (default = Simple) — the method for MA drawing.
* **Percentage** (default = 2) — number of percents to vertically shift the upper and lower bands compared to the central line.

![](https://c.mql5.com/18/158/Band_Moving_Average__1.png)

The best way to use this indicator is to attach it to EUR/USD H4 chart (example shown above) and to sell when the price reaches upper band and to buy when the price reaches lower band. Moderate stop-loss level is advised in both cases as the price can sometimes break those levels or the lines may change directions suddenly.
