# Robustness Lab: Market regime indicator (bias-corrected Hurst, efficiency ratio, volatility)

- **Catégorie** : Indicators
- **Auteur** : [Panagiotis Paterakis](https://www.mql5.com/en/users/paterakis_dev)
- **Publié** : 2026-11-29T21:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80250
- **Fichiers** : `RL_Regime.mq5`, `RL_Common.mqh`

> Classifies the market as trend, mean-reversion or noise using three public measures: the Hurst exponent by rescaled range with small-sample bias correction, Kaufman's efficiency ratio and the percentile of the current ATR. A colour strip shows the regime bar by bar, and a panel shows the regime on M15, H1, H4 and D1 at the same time. Part of the free Robustness Lab set.

## Description

Plain rescaled-range Hurst estimates are biased upwards on short windows: on pure random data with 128 returns they read around 0.58, which looks like a trend that is not there. This indicator corrects for that.

![Market regime indicator, EURUSD H4](https://c.mql5.com/18/562/regime_eurusd_h4.png "Market regime indicator, EURUSD H4")

### How it works

* **Hurst exponent:** R/S is measured on several window sizes and compared with the Anis-Lloyd / Peters expected value for random data. The remaining offset is calibrated once on simulated noise, so random data reads close to 0.50. Even corrected, a 128-return estimate has a standard error of about 0.08, so treat it as context, not as a stand-alone signal.
* **Efficiency ratio:** net move divided by the total path travelled over the period (0 = pure back and forth, 1 = straight line).
* **Volatility percentile:** where the current ATR sits within its own recent history.
* **Regime:** trend when Hurst is at or above the upper level and the efficiency ratio is at or above its level; mean-reversion when Hurst is at or below the lower level; noise otherwise.

### On the chart

* Blue line: bias-corrected Hurst, with levels at 0.45, 0.50 and 0.55.
* Gold line: efficiency ratio. Dotted line: volatility percentile.
* Colour strip at the bottom: green = trend, orange = mean-reversion, grey = noise.
* Panel: regime, Hurst, efficiency ratio and volatility state on M15, H1, H4 and D1.

### Inputs

Hurst window (returns), efficiency ratio period, ATR period, volatility lookback, Hurst levels for trend and mean-reversion, efficiency ratio level for trend, bars to calculate, show panel.

### Notes

* Requires RL\_Common.mqh in MQL5\Include\RobustnessLab (included).
* The indicator describes the recent past. It does not predict the next move.

The screenshot shows EURUSD H4 on a MetaQuotes demo account.
