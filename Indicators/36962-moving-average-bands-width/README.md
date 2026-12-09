# Moving Average Bands Width

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-10-28T10:45Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/36962
- **Fichiers** : `Moving_Average_Bands_Width.mq5`

> Moving Average Bands Width

## Description

According to the author Vitali Apirine, the width of the moving average bands indicator can be used as an indicator of volatility.

> **Vitali Apirine:**
>
> The distance between the bands will widen as volatility increases and will narrow as volatility decreases. The moving average band width (MABW) measures the percentage difference between the bands. Changes in this difference may indicate a forthcoming move or change in the trend.

In this version the only deviation from the original published in TASC August 2021 magazine is that the indicator is drawing periods when the bands width is reaching its extreme lows in red (as a possible sign of expansion after extreme congestion)

![](https://c.mql5.com/18/295/Capture_cb__10.png)

[![](https://c.mql5.com/18/295/Capture__21.png)](https://c.mql5.com/18/295/Capture__20.png "https://c.mql5.com/18/100/Capture__10.png")

**Recommendations:**

* It is not a directional indicator - it indicates volatility
* You can probably use it for indication of possible trend changes (after the lower extremes are reached) or trend continuation after a period of ranging
