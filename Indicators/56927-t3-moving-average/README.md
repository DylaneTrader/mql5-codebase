# T3 Moving Average

- **Catégorie** : Indicators
- **Auteur** : [Salman Soltaniyan](https://www.mql5.com/en/users/salmansoltaniyan)
- **Publié** : 2025-03-11T11:16Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/56927
- **Fichiers** : `T3.mq5`

> The T3 Indicator is an advanced moving average that combines six exponential moving averages to provide smoother price action with reduced lag compared to traditional moving averages.

## Description

The T3 Indicator is an advanced moving average developed by Tim Tillson that reduces lag while maintaining a smooth curve that filters market noise. Unlike traditional moving averages, the T3 combines multiple exponential moving averages (EMAs) to achieve superior responsiveness to genuine price movement.

## Calculation Method

The T3 is calculated using a cascade of six exponential moving averages with a weighting system based on the volume factor. The formula uses specific coefficients to combine these EMAs:

1. First, six sequential EMAs are calculated where each EMA takes the output of the previous EMA as input
2. The T3 formula then combines these EMAs with coefficients derived from the volume factor:

   T3 = c1\*EMA6 + c2\*EMA5 + c3\*EMA4 + c4\*EMA3

   Where:
   * c1 = -factor³
   * c2 = 3*factor² + 3*factor³
   * c3 = -6*factor² - 3*factor - 3\*factor³
   * c4 = 1 + 3*factor + factor³ + 3*factor²

## Input Parameters

* **T3\_Length**: Period length for the EMAs (default: 12)
* **T3\_Factor**: Volume factor that controls the smoothness vs. responsiveness (default: 0.7)
  + Higher values (closer to 1) create smoother lines with more lag
  + Lower values (closer to 0) create more responsive lines with less lag

## Usage

The T3 Indicator can be used for:

* Trend identification (direction of the T3 line)
* Trading signals (price crossing the T3 line)
* Support and resistance levels
* Filtering short-term market noise

## Installation

Place the file in your MetaTrader 5 indicators folder and attach it to any chart. Adjust the input parameters to suit your trading strategy and timeframe.

 [![](https://c.mql5.com/18/160/Screenshot_2025-03-11_144444__1.png)](https://c.mql5.com/18/160/Screenshot_2025-03-11_144444.png "https://c.mql5.com/18/160/Screenshot_2025-03-11_144444.png")
