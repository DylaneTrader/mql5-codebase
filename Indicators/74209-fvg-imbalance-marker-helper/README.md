# FVG Imbalance Marker Helper

- **Catégorie** : Indicators
- **Auteur** : [Talal N Z Aljarusha](https://www.mql5.com/en/users/talaleissa)
- **Publié** : 2026-06-21T08:08Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/74209
- **Fichiers** : `FVG_Imbalance_Marker_Helper.mq5`

> A small educational MetaTrader 5 indicator that marks simple three-candle bullish and bearish Fair Value Gaps on the chart.

## Description

FVG Imbalance Marker Helper is a small educational indicator for MetaTrader 5. It marks simple bullish and bearish Fair Value Gaps directly on the chart using a compact three-candle rule.

![FVG Imbalance Marker preview](https://c.mql5.com/18/180/fvg_imbalance_marker_screenshot__1.jpg)

The logic is intentionally simple. A bullish FVG is detected when the third candle low remains above the first candle high. A bearish FVG is detected when the third candle high remains below the first candle low. The gap must also be larger than a configurable minimum size in points.

Detected gaps are drawn as rectangles and extended a small number of bars to the right. This keeps the chart readable and makes it easier to study recent imbalance areas without turning the indicator into a full trading system.

Inputs:

InpLookbackBars - number of bars to scan.

InpMinGapPoints - minimum gap size in points.

InpExtendBars - how many bars the rectangle is extended to the right.

InpHideFilledGaps - hide gaps after price later returns through the gap boundary.

InpBullishColor - color for bullish gaps.

InpBearishColor - color for bearish gaps.

InpTransparency - rectangle transparency.

InpObjectPrefix - prefix used for chart object names.

This indicator does not generate buy or sell signals. It is only a visual helper and a clean starting point for developers who want to study how simple FVG detection can be implemented in MQL5.
