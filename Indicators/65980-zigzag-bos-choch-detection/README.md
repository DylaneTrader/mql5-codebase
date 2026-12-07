# ZigZag BOS CHoCH Detection

- **Catégorie** : Indicators
- **Auteur** : [Tshidiso Ephraim Mpakanyane](https://www.mql5.com/en/users/protimetrader)
- **Publié** : 2026-02-15T00:59Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/65980
- **Fichiers** : `ZigZagBOSCHoCH.mq5`

> ZigZag BOS CHoCH Detection indicator is based on the original MetaQuotes ZigZag algorithm and extends it by detecting and marking market structure events. It tracks recent ZigZag swing points and automatically identifies Break of Structure (BOS) and Change of Character (CHoCH) using pivot trend confirmation. BOS and CHoCH levels are drawn directly on the chart with labeled horizontal lines for clearer price action analysis.

## Description

**Features:**

* **Classic ZigZag swing detection** (Depth / Deviation / Backstep) using the standard MQL5 ZigZag approach.
* **Automatic pivot tracking** (recent swing points are stored internally for structure analysis).
* **Break of Structure (BOS)** detection:
  + Marks continuation breaks in the same structure direction.
  + Draws a horizontal level and labels it "BOS".
* **Change of Character (CHoCH)** detection:
  + Marks the first break against the previous structure direction.
  + Draws a horizontal level and labels it "CHoCH".
* **Clean chart objects**:
  + Lines and labels are drawn directly on the chart for clear visibility.
  + Updates on new bars to avoid unnecessary redraws.

**Parameters:**

| Parameter Name | Description |
| --- | --- |
| InpLookback | How many bars to scan when collecting recent ZigZag pivots for structure detection. |
| InpDepth | ZigZag Depth (standard MQL5 ZigZag parameter). |
| InpDeviation | ZigZag Deviation in points (standard MQL5 ZigZag parameter). |
| InpBackstep | ZigZag Backstep (standard MQL5 ZigZag parameter). |

**Notes and Limitations:**

* **ZigZag repaints:** Like all ZigZag-based tools, swing points can update until a leg is confirmed. BOS/CHoCH levels may shift accordingly.
* **Close-based confirmation:** Break detection is evaluated using candle closes relative to the relevant swing level.
* **Chart objects:** BOS/CHoCH levels are drawn using chart objects (lines + text labels).
* **Performance:** Very large lookback values may reduce performance on slower devices or low timeframes.

**Screenshots:**

![](https://c.mql5.com/18/176/Screenshot_1.png)

**Conclusion:**

This indicator combines the reliability of the **standard MQL5 ZigZag** with clear **BOS/CHoCH** market-structure labeling. It’s a lightweight visual tool for traders who want swing-based structure confirmation directly on the chart.
