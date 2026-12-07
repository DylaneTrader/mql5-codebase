# RSI adjusted SuperTrend

- **Catégorie** : Indicators
- **Auteur** : [Mohammed Kaddour](https://www.mql5.com/en/users/mohkadd)
- **Publié** : 2025-09-19T15:44Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/63920
- **Fichiers** : `Trend_Rider.mq5`

> simple atr supertrend with rsi filter

## Description

**aRSI Calculation & Usage:**

* Subtract 50 from RSI → take absolute value → divide by 100 or 50 (setting: *Divide RSI value by*) → gives **aRSI** (percentage-like).
* Bands adjustment:

  + Lower band = lower − (lower × aRSI)
  + Upper band = upper + (upper × aRSI)
* Option: Toggle *Show Regular ST* to view standard SuperTrend.

**Settings:**

* Factor (for both STs)
* ATR length (for STs)
* RSI length (for aRSI ST)

[![screenshot](https://c.mql5.com/18/168/Capture123__2.PNG "screenshot")](https://c.mql5.com/18/168/Capture123__1.PNG "https://c.mql5.com/18/168/Capture123__1.PNG")
