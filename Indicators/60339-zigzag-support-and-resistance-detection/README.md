# ZigZag Support and Resistance Detection

- **Catégorie** : Indicators
- **Auteur** : [Tshidiso Ephraim Mpakanyane](https://www.mql5.com/en/users/protimetrader)
- **Publié** : 2026-03-24T00:35Z
- **Mis à jour** : 2026-03-30T06:45Z
- **Source** : https://www.mql5.com/en/code/60339
- **Fichiers** : `ZigZagSNRDetection.mq5`

> ZigZag SNR Detection identifies support and resistance levels using ZigZag pivot points.

## Description

**Features:**

* Detects key support and resistance levels using ZigZag pivot points.
* Identifies high and low extremes to calculate levels.
* Optional display of closed and open levels for historical analysis.
* Adjustable ZigZag parameters: Depth, Deviation, and Backstep.
* Interactive labels display the level type and timeframe.
* Works on all standard MetaTrader symbols and intraday to daily timeframes.

**Parameters:**

| Parameter Name | Description |
| --- | --- |
| InpLookback | Total number of bars to analyze for level detection. |
| InpDepth | ZigZag Depth parameter to identify pivots. |
| InpDeviation | ZigZag Deviation to filter minor price fluctuations. |
| InpBackstep | ZigZag Backstep to avoid false pivot points. |
| InpDrawClosed | Show levels that have already been broken. |
| InpDrawZigZag | Display the ZigZag line on the chart. |
| InpDrawLabels | Display text labels for each level. |

**How to Use:**

A simple step-by-step guide:

1. Attach the indicator to a chart of your chosen symbol and timeframe.
2. Adjust ZigZag parameters (Depth, Deviation, Backstep) to suit your analysis style.
3. Choose whether to display closed levels, ZigZag line, and labels.
4. The indicator will display support and resistance levels and highlight clusters of pivots.
5. Observe the chart for areas where multiple levels converge to identify potential zones of interest.

Understanding Support and Resistance Levels:

* Support levels are drawn from low pivots; resistance levels are drawn from high pivots.
* Open levels extend to the current bar, while closed levels have been broken.
* Labels indicate the type of level (S for Support, R for Resistance) and the chart timeframe.

**Screenshots:**

![](https://c.mql5.com/18/178/BTCUSDM1.png)

**Conclusion:**

ZigZag SNR Detection provides a structured view of support and resistance levels. It helps analyze price behavior while maintaining a visual presentation of market structure.
