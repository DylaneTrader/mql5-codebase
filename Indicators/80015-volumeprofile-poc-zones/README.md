# VolumeProfile_POC_Zones

- **Catégorie** : Indicators
- **Auteur** : [Andriy Sydoruk](https://www.mql5.com/en/users/andreys)
- **Publié** : 2026-11-24T17:17Z
- **Mis à jour** : 2026-11-24T17:28Z
- **Source** : https://www.mql5.com/en/code/80015
- **Fichiers** : `VolumeProfile_POC_Zones.mq5`

> Dynamic Volume Profile indicator for MetaTrader 5 displaying horizontal volume distribution, Point of Control (POC), and Value Area (VAH/VAL) zones. Includes a layout switcher to anchor the histogram on either the right or left side of the lookback range.

## Description

**Dynamic Volume Profile & POC ( VolumeProfile\_POC\_Zones )**  is a lightweight, standalone market-profile indicator for MetaTrader 5 that visualizes horizontal volume concentration across a configurable lookback window. It highlights the exact price levels where the market spent the most time and trading activity, automatically identifying the **Point of Control (POC)**  and **Value Area (VAH / VAL)** .

![forex-stars-a](https://c.mql5.com/18/562/forex-stars-a__1.png "forex-stars-a")

Figure 1. Dynamic Volume Profile & POC on XAUUSD (H1) with Right-Side histogram alignment, highlighting the Point of Control (POC: 4022.20) and Value Area boundaries (VAH / VAL).

Core Logic & Market Mechanics

Traditional volume indicators plot vertical bars at the bottom of the chart, showing *when*  volume occurred. **Volume Profile**  plots volume horizontally along the price axis, showing *where*  institutional accumulation, distribution, and fair-value equilibrium took place:

* **Point of Control (POC):**  The single price level with the highest traded volume within the lookback range. It acts as a strong price magnet and primary support/resistance pivot.
* **Value Area (70% Volume — VAH & VAL):**  The price zone containing a specified percentage (default 70% ) of total volume around the POC. Breakouts above **Value Area High (VAH)**  or below **Value Area Low (VAL)**  signal directional imbalance, while rejections back inside the Value Area often lead to mean-reversion moves toward the POC.
* **Flexible Histogram Alignment:**  A built-in placement switcher allows anchoring the horizontal histogram either on the **Right Side**  (extending left from the current price) or on the **Left Side**  (overlaying the start of the lookback range).

![forex-stars-b](https://c.mql5.com/18/562/forex-stars-b__1.png "forex-stars-b")

Figure 2. XAUUSD (M1): Real-time volume accumulation near the bottom of a bearish impulse, showing price rotation and consolidation around the POC (3904.29).

How to Interpret the Indicator

1. **Price Acceptance vs. Rejection:**  When price consolidates near the **POC**  (crimson line), the market is in balance. When price moves away from the Value Area and fails to hold beyond **VAH**  or **VAL**  (green dashed lines), look for rotation back toward the POC. Figure 3. EURUSD (H1) using Left-Side histogram overlay: price breaks below Value Area Low (VAL), finds support, and later rotates back to retest the Point of Control (POC: 1.11968) as resistance.![forex-stars-c](https://c.mql5.com/18/562/forex-stars-c__1.png "forex-stars-c")
2. **High-Volume Nodes (HVN) vs. Low-Volume Nodes (LVN):**  Wide blue/crimson histogram bars represent strong support/resistance clusters where price tends to stall. Thin silver bars represent low-liquidity pockets through which price usually travels rapidly. Figure 4. USDJPY (H1): High-Volume Node (HVN) distribution cluster around POC (158.129) followed by rapid price displacement through a Low-Volume Node (LVN) liquidity pocket toward VAL (157.086).![forex-stars-d](https://c.mql5.com/18/562/forex-stars-d__1.png "forex-stars-d")

Input Parameters

* **Volume Profile Settings:**  
  + InpLookbackBars — Number of recent bars included in the volume profile calculation (default: 150 ).
  + InpPriceBins — Number of horizontal price intervals (histogram rows) dividing the high-low range (default: 40 ).
  + InpValueAreaPercent — Percentage of total volume used to define the Value Area boundaries (default: 70.0 ).
  + InpVolumeSource — Volume data mode: Auto (uses real exchange volume if available, otherwise falls back to tick volume), Force Tick Volume , or Force Real Volume (default: VOL\_AUTO ).
* **Layout & Display Mode:**  
  + InpProfilePosition — Switcher between Right Side (near current price) and Left Side (overlay on lookback start) alignment (default: POS\_RIGHT\_SIDE ).
  + InpMaxBarWidthRatio — Maximum horizontal width of the POC bar as a fraction of the lookback window (default: 0.35 ).
  + InpShowPocLine — Show or hide the horizontal Point of Control line (default: true ).
  + InpShowVaLines — Show or hide the VAH and VAL boundary lines (default: true ).
  + InpShowLabels — Display price labels ( POC , VAH , VAL ) next to the level lines (default: true ).
* **Color Scheme:**  
  + InpColorPoc — Color of the maximum volume bar and POC line (default: clrCrimson ).
  + InpColorVa — Color of histogram bars inside the Value Area (default: clrDodgerBlue ).
  + InpColorOutVa — Color of histogram bars outside the Value Area (default: clrSilver ).
  + InpColorVaLine — Color of the VAH and VAL boundary lines (default: clrMediumSeaGreen ).

Usage Recommendations

* Works out-of-the-box on any Forex pair, Gold ( XAUUSD ), indices, and exchange-traded futures/stocks across all timeframes.

![forex-stars-e](https://c.mql5.com/18/562/forex-stars-e.png "forex-stars-e")

Figure 5. GBPUSD (M15): Intraday market profile identifying the fair-value equilibrium zone (VAH–VAL) and bearish trend continuation after breaking below VAL (1.33245).
