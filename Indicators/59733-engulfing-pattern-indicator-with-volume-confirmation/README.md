# Engulfing Pattern Indicator with Volume Confirmation

- **Catégorie** : Indicators
- **Auteur** : [Ezequiel Henrique Melo Do Nascimento](https://www.mql5.com/en/users/ezhenrique)
- **Publié** : 2025-05-27T00:03Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/59733
- **Fichiers** : `VolumeEngulfingPattern.mq5`

> This indicator detects bullish and bearish engulfing candlestick patterns with an optional volume filter to highlight stronger signals.

## Description

### **Description:**

This indicator identifies **bullish and bearish engulfing candlestick patterns** on the chart and optionally confirms them with volume. When the volume of the current candle exceeds that of the previous one, the pattern is considered stronger and more reliable. The user can choose whether or not to apply this volume confirmation filter.

**External Inputs:**

* BullishArrowColor : Color of the arrow marking bullish engulfing patterns.
* BearishArrowColor : Color of the arrow marking bearish engulfing patterns.
* UseVolumeFilter : Enables or disables volume confirmation.

**How to Interpret:**  
 An arrow pointing upward below a candle indicates a bullish engulfing pattern, while a downward arrow above a candle indicates a bearish engulfing pattern. When volume confirmation is enabled, only engulfing patterns with increasing volume are shown.

---

### **Illustration:**

**![Engulfing Pattern Indicator — Visual Chart Example](https://c.mql5.com/18/163/volume_engulfing_preview.png "Engulfing Pattern Indicator — Visual Chart Example")**
