# MACD Histogram MC

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2025-10-19T15:35Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/65050
- **Fichiers** : `macd_histogram_mc.mq5`

> MACD Histogram

## Description

**1. Definition:**  
The MACD Histogram (MACD-H) is the bar chart component of the MACD indicator, representing the **difference** between the MACD line and the Signal line. Formula:  MACD Histogram = MACD Line - Signal Line .

**2. Core Meaning:**  
It measures the **momentum** of a trend, indicating whether the trend is accelerating or decelerating.

* **Bars lengthening & above the zero line:** Buying momentum is strengthening.
* **Bars lengthening & below the zero line:** Selling momentum is strengthening.
* **Bars shortening:** Momentum is weakening, warning of a potential trend reversal or consolidation.
* **Bars crossing the zero line:** Signals the crossover point between the MACD line and the Signal line.

[![](https://c.mql5.com/18/170/Screenshot_2025-10-19_222302__7.jpg)](https://c.mql5.com/18/170/Screenshot_2025-10-19_222302__6.jpg "https://c.mql5.com/18/170/Screenshot_2025-10-19_222302__6.jpg")

**Note:** The MACD Histogram is a powerful signal filter, but it should be combined with other indicators and trend analysis for optimal results.
