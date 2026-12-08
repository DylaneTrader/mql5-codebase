# ADX Indicator (MQL5)

- **Catégorie** : Indicators
- **Auteur** : [Satnam Singh](https://www.mql5.com/en/users/singhsatnam)
- **Publié** : 2025-05-13T10:49Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/59342
- **Fichiers** : `ADX.mq5`

> The ADX (Average Directional Index) Smoothed indicator enhances the standard ADX by applying dual exponential smoothing filters to reduce noise and provide clearer trend signals. It plots three lines: smoothed +DI (blue), -DI (red), and the main ADX line (green). This refined version helps traders identify trend strength and potential direction changes with reduced false signals. The indicator excels at confirming established trends and warning of weakening momentum before actual price reversals occur, making it valuable for both trend following strategies and determining optimal entry/exit points.

## Description

This ADX Smoothed indicator offers significant improvements over traditional implementations. Key enhancements include:

* Robust Error Prevention with comprehensive bounds checking to eliminate array out-of-range errors
* Optimized Performance using efficient buffer management and data acquisition techniques
* Reliable Calculation Logic with fail-safe indexing and proper initialization
* Resource-Efficient Design featuring proper handle management and memory allocation
* Modern MQL5 Structure utilizing dedicated indicator properties and typed buffer assignments

These improvements result in a more stable, efficient, and maintainable indicator that meets professional trading standards while retaining the core ADX smoothing algorithm's analytical value.

[![](https://c.mql5.com/18/162/ADX__1.jpg)](https://c.mql5.com/18/162/ADX.jpg "https://c.mql5.com/18/162/ADX.jpg")
