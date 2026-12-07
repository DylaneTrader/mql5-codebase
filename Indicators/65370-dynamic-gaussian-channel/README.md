# Dynamic Gaussian Channel

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2025-11-28T13:25Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/65370
- **Fichiers** : `Dynamic_Gaussian_Channel.mq5`

> This indicator builds a dynamic price channel using Gaussian smoothing to determine support and resistance lines. It calculates smoothed high and low price values for a given period, finds their extrema and displays three lines: upper resistance (maximum of smoothed high), lower support (minimum of smoothed low) and the middle line between them, forming an adaptive trading channel.

## Description

## Brief description of "Dynamic Gaussian Channel" indicator

### Purpose

The indicator builds dynamic support and resistance levels based on smoothed price data using Gaussian filter.

### Key features

* **Three lines**: resistance (DRAW\_LINE), median (DRAW\_LINE), support (DRAW\_LINE).
* **Algorithm**:

  + Applies Gaussian smoothing to high/low prices
  + Finds extrema for the specified period
  + Builds a channel based on the smoothed values
* **Customisable parameters**:

  + Calculation period (InpPeriod)
  + Line colours and styles for each level

### Working principle

1. **Initialisation**: calculates Gaussian filter weights for smoothing
2. **Smoothing**: applies the filter to high and low prices
3. **Definition of levels**:

   * Resistance = maximum of smoothed high for the period
   * Support = minimum of smoothed low for the period
   * Median = average between support and resistance

### Implementation Features

* Uses indicator buffers for three levels
* Gaussian filter with 5 bars window
* Optimised recalculation of new bars only
* Supports various timeframes

The indicator is useful for identifying dynamic support/resistance levels and defining price channels in the market.

[![Screen 1](https://c.mql5.com/18/170/b0y0hq_h4bznc_83258.png "Screen 1")](https://c.mql5.com/18/170/yjrxgo_acg69f_13250.png "https://c.mql5.com/18/170/yjrxgo_acg69f_13250.png")

[![Screen 2](https://c.mql5.com/18/170/248grw_pu7ggg_j324y.png "Screen 2")](https://c.mql5.com/18/170/la1vmg_ijqcg4_y324k.png "https://c.mql5.com/18/170/la1vmg_ijqcg4_y324k.png")

[![Screen 3](https://c.mql5.com/18/170/p0k0av_i556ot_8323u.png "Screen 3")](https://c.mql5.com/18/170/rc38wn_hu3spo_q323b.png "https://c.mql5.com/18/170/rc38wn_hu3spo_q323b.png")
