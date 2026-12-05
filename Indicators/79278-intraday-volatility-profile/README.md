# Intraday Volatility Profile

- **Catégorie** : Indicators
- **Auteur** : [Dario Cadeddu](https://www.mql5.com/en/users/dario.cadeddu)
- **Publié** : 2026-11-19T22:59Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79278
- **Fichiers** : `IntradayVolatilityProfile.mq5`

> Typical range of each time of day (median of the previous N days) versus the actual range of the bar. Shows when the market really moves. No look-ahead, no repainting. M1 to H1.

## Description

How much does EURUSD usually move between 15:30 and 15:45? And is the current bar quiet or busy for its time of day?

![IntradayVolatilityProfile_EURUSD](https://c.mql5.com/18/561/IntradayVolatilityProfile_EURUSD_M15__1.png "IntradayVolatilityProfile_EURUSD")

Intraday Volatility Profile answers both questions in a separate window:

* **Histogram:** the TYPICAL range of each time slot, computed as the median (or mean) of the same slot over the previous N days. Slots that are much busier than the daily average (London open, US data releases) are highlighted in turquoise.
* **Orange line:** the ACTUAL range of each bar.
* **Info text:** the typical range now, the current bar compared with it (for example 1.35x), and the busiest and quietest times of the day.

When the orange line stays well above the histogram, the market is more active than usual for that hour. When it stays below, the session is quieter than normal.

**Practical uses**

* Size stops and targets for the time you trade, not for a daily average.
* See which hours are worth watching for your symbol, and which are mostly noise.
* Spot unusual activity: a bar at twice its typical range is information.

**How it is calculated**

* Range of a bar = high - low, in pips for 3/5-digit symbols, in points for other symbols.
* Typical range of a slot = median of that slot's ranges over the previous N days (default 20). Only past days are used, so values never change after the fact.
* Busy slot = typical range at least InpBusyRatio times (default 1.5) the average of all slots.
* Times are server time.

**Inputs**

* InpDays: days used for the typical range (20)
* InpUseMedian: use median (true) or mean (false)
* InpBusyRatio: highlight ratio for busy slots (1.5)
* InpShowActual, InpShowInfo, InpInfoColor, InpInfoSize: display options

**Timeframes:** M1, M5, M15, M30, H1.

**Notes**

* The profile describes what happened on previous days. It is not a forecast of the next bar.
* Around daylight-saving changes the profile shifts by one hour for a few days, until the new days fill the window.

If you need a calibrated forecast of the next hour's range (with 80% and 95% bands), see VolBand Pro in my profile.
