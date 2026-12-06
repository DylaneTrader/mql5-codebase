# RJO Daily Pivot Levels  Classic and  Fibonacci for MT5

- **Catégorie** : Indicators
- **Auteur** : [Jodi Renaldi](https://www.mql5.com/en/users/sukses288)
- **Publié** : 2026-09-08T15:32Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/77123
- **Fichiers** : `RJO_Daily_Pivot_Levels_MT5_V1_0.mq5`

> Daily Pivot Points indicator for MetaTrader 5 with Classic and Fibonacci methods. Displays PP, R1-R3 and S1-S3 using the previous completed daily candle.

## Description

![](https://c.mql5.com/18/184/RJO_Daily_Pivot_Classic2__1.png) ![](https://c.mql5.com/18/184/RJO_Daily_Pivot_Fibonanci__1.png)

**RJO Daily Pivot Levels** is a lightweight Daily Pivot Points indicator for MetaTrader 5.

The indicator calculates the current day's pivot levels using the High, Low and Close of the previous completed D1 candle.

**Features:**

* Pivot Point (PP)
* Resistance levels R1, R2 and R3
* Support levels S1, S2 and S3
* Classic Pivot calculation
* Fibonacci Pivot calculation
* Works on all chart timeframes
* Individual levels can be enabled or disabled
* Customizable line colors, styles and widths
* Optional price labels
* Uses the previous completed daily candle

**Classic method:**  
 PP = (High + Low + Close) / 3

**Fibonacci method:**  
 Levels are calculated from PP using 0.382, 0.618 and 1.000 of the previous day's range.

The indicator does not open or manage trades. It is intended as a simple support and resistance analysis tool.
