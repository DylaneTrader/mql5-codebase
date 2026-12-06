# Volatility Regime Percentile

- **Catégorie** : Indicators
- **Auteur** : [Winston Teddy Meyn](https://www.mql5.com/en/users/teddymeyn)
- **Publié** : 2026-11-19T05:08Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79782
- **Fichiers** : `Volatility_Regime_Percentile.mq5`

> Ranks the current ATR against its own recent history and colours each bar as a LOW, NORMAL or HIGH volatility regime, with a panel showing ATR in price and points, ATR vs its median and how long the regime has held.

## Description

**Volatility Regime Percentile** answers a simple question: *is the market quiet or busy right now compared with its own recent history?* Instead of reading a raw ATR value that means something different on every symbol and timeframe, it converts ATR into a **percentile rank from 0 to 100**, so the same thresholds work on gold, oil, forex pairs and indices.![](https://c.mql5.com/18/561/VRP_XAUUSD_H1.png)

**How it works**

* The indicator calculates the **ATR** (default 14) on the chart timeframe.
* For every bar it looks at the last **N bars** (default 250) and counts the share of them whose ATR was less than or equal to the current ATR. That share is the **percentile rank**.
* The histogram is coloured by regime:
  + **Blue - LOW** volatility: percentile at or below the low threshold (default 25)
  + **Grey - NORMAL** volatility
  + **Orange - HIGH** volatility: percentile at or above the high threshold (default 75)
* Dotted levels mark the two thresholds.

**Panel**

* Current **regime** (coloured).
* **ATR** in price and in points (for example on XAUUSD with 3-digit pricing, 20.65 = 2065 points).
* **Percentile** and **ATR vs median** of the lookback window (1.00 = typical, 1.50 = 50% above typical).
* **Typical range**: the 25th and 75th percentile ATR values of the window.
* **Held**: how many bars the current regime has lasted.

**Ideas for use**

* Size stop-losses and targets to the current regime instead of fixed values.
* Spot compression (long LOW stretches) that often comes before expansion.
* Filter strategies: for example, trade breakouts only in NORMAL/HIGH regimes, or mean-reversion only in LOW regimes.
* Compare sessions: on gold and oil the regime usually changes around the London and New York opens.

**Alerts**

Optional alert when a closed bar changes regime (one alert per bar).

**Notes**

* Works on any symbol and timeframe. It needs at least ATR period + lookback bars of history.
* Information only. It does not open, close or modify trades, and it does not predict price direction.

**Inputs**

| Input | Default | Description |
| --- | --- | --- |
| ATR period | 14 | Period of the ATR |
| Lookback bars for the percentile rank | 250 | Window used to rank the current ATR |
| Low-volatility threshold (percentile) | 25 | At or below = LOW regime |
| High-volatility threshold (percentile) | 75 | At or above = HIGH regime |
| Show info panel | true | Shows the panel in the indicator window |
| Panel on the right side | true | false = left side |
| Panel text colour | Silver | Colour of the panel text |
| Panel font size | 9 | Font size of the panel |
| Alert when a closed bar changes regime | false | Pop-up alert on a regime change |
