# DeltaFusionLite

- **Catégorie** : Indicators
- **Auteur** : [Francesco Secchi](https://www.mql5.com/en/users/francescosecchi)
- **Publié** : 2025-12-06T02:50Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/66864
- **Fichiers** : `DeltaFusionLite.mq5`

> DeltaFusion Lite is the simplified version of the DeltaFusionPro indicator for MT4. It calculates and displays Cumulative Delta and Net Delta, giving traders a clear view of buying and selling pressure within each candle. By analyzing the distribution of volume between bid and ask, it helps identify market sentiment shifts, potential reversals, and various types of divergences between price and volume.

## Description

[![DeltaFusionLite](https://c.mql5.com/18/172/Screenshot_2025-12-06_024205__1.png "DeltaFusionLite")](https://c.mql5.com/18/172/Screenshot_2025-12-06_024205.png "https://c.mql5.com/18/172/Screenshot_2025-12-06_024205.png")

  

**Key Features:**

**Cumulative Delta**: Tracks aggregated buy and sell volume over time.  
**Net Delta**: Shows the difference between buying and selling pressure for each bar.  
**Session Reset**: Allows custom session start times for intraday analysis.  
**Smoothing**: Includes EMA smoothing for cleaner and more readable delta curves.

**Purpose:**  
 Ideal for traders who want to monitor order flow dynamics, volume imbalances, and divergences between price and delta without complex multi-timeframe calculations. It’s lightweight, fast, and focused on essential delta metrics.

**Examples of Divergences Detectable with DeltaFusion Lite:**

  

**Bullish Divergence**  
 Price makes new lows, but **Net Delta** shows higher lows → selling pressure is weakening, possible bullish reversal.

**Bearish Divergence**

Price makes new highs, but **Net Delta** shows lower highs → buying pressure is fading, possible bearish reversal.

**Hidden Divergence**

Price makes a higher low, while **Cumulative Delta** makes a lower low → confirms continuation of the bullish trend.

**Exhaustion Divergence**

Strong price movement without confirmation in delta → indicates low participation, possible correction ahead.
