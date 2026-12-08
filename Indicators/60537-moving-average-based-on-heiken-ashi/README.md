# Moving Average based on Heiken-Ashi

- **Catégorie** : Indicators
- **Auteur** : [Tshidiso Ephraim Mpakanyane](https://www.mql5.com/en/users/protimetrader)
- **Publié** : 2025-06-17T11:15Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/60537
- **Fichiers** : `Heiken_Ashi_MA.mq5`

> This is a Moving Average indicator based on Heiken-Ashi candles instead of raw market price.

## Description

**Features:**

* Works on **all symbols**.
* The indicator is **multi time-frame**.
* Uses **colors** for up and down trend to better visualize true market trend.

**Inputs:**

* Time-frame - change the time-frame for indicator calculations.
* Period - change MA period.
* Shift - change MA shift.
* Method - change MA method.
* Price - change price type.

Here is an example of 3 MA's for 5 minutes, 10 minutes and 15 minutes time-frames on a 5 minutes chart.

![](https://c.mql5.com/18/164/EURUSDM5_HAMA_MT.png)

The indicator only draws the MA line and not the Heiken-Ashi candles, here is an example with Heiken-Ashi candles.

![](https://c.mql5.com/18/164/EURUSDM5_HAMA.png)

The indicator only calculates the Heiken-Ashi candles but the code inside CalculateHeikenAshi can be modified to calculate new OHLC data.

Here is an example of Heiken-Ashi Smoothed calculation.

![](https://c.mql5.com/18/164/EURUSDM5_HAMA_4.png)

Heiken-Ashi smoothed is a more reliable trend following tool, better for swing trading and filter entries.

Or we can replace the code with Heiken-Ashi smoothed using ATR.

![](https://c.mql5.com/18/164/EURUSDM5_HAMA_5.png)

The Heiken-Ashi smoothed ATR provides a smooth baseline for setting dynamic stop-loss/take-profit levels.
