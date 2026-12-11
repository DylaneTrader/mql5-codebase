# Kito ATR Regime Classifier

- **Catégorie** : Indicators
- **Auteur** : [Okechukwu Maxwell Okeke](https://www.mql5.com/en/users/kitotac)
- **Publié** : 2026-12-11T12:26Z
- **Mis à jour** : 2026-12-11T12:26Z
- **Source** : https://www.mql5.com/en/code/80895
- **Fichiers** : `Kito_ATR_Regime_Classifier.mq5`

> A closed-bar volatility regime indicator that uses ATR percentile ranking to classify compression, normal volatility and expansion conditions.

## Description

![Figure 1. Kito ATR Regime Classifier on XAUUSD H1, displaying compression, normal volatility and expansion regimes.](https://c.mql5.com/18/564/Kito_ATR_Regime_Classifier_CodeBase.png "Figure 1. Kito ATR Regime Classifier on XAUUSD H1, displaying compression, normal volatility and expansion regimes.")

Kito ATR Regime Classifier is a standalone indicator for MetaTrader 5 that classifies market volatility into compression, normal and expansion regimes using the percentile rank of Average True Range (ATR).

Rather than applying fixed ATR thresholds, the indicator compares current volatility with historical volatility observations. This allows the classification method to adapt to different financial instruments and chart timeframes.

**Calculation method**

The indicator calculates ATR for each closed candle and compares its value with the preceding ATR observations within the configured lookback period.

The percentile rank is calculated as:

Percentile = 100 × (Lower + 0.5 × Equal) / N

Lower represents the number of historical ATR values below the evaluated ATR value. Equal represents the number of equivalent observations, while N represents the total number of historical observations.

The resulting percentile ranges from 0 to 100.

The indicator displays three volatility classifications:

* Blue: Compression. ATR percentile is at or below the compression threshold.
* Grey: Normal volatility. ATR percentile is between the compression and expansion thresholds.
* Orange-red: Expansion. ATR percentile is at or above the expansion threshold.

Only closed candles are classified. The current forming candle is excluded from the calculation.

**Input parameters**

ATRPeriod (14): Specifies the calculation period of the Average True Range indicator.

PercentileLookback (100): Specifies the number of preceding ATR observations used to calculate the percentile rank.

CompressionBelow (20.0): Defines the upper percentile boundary for volatility compression.

ExpansionAbove (80.0): Defines the lower percentile boundary for volatility expansion.

HistoryBars (3000): Specifies the maximum number of historical candles to be evaluated and displayed.

**Practical application**

The indicator can assist traders in identifying periods of relatively low or high volatility. Compression conditions can be monitored when studying consolidation and developing chart formations, while expansion conditions can be examined alongside structural breakouts and directional price movements.

The indicator measures relative volatility and does not determine market direction. Compression does not guarantee an upcoming breakout, and expansion does not necessarily indicate trend continuation.

The indicator can also serve as a reusable volatility classification component for developers building Expert Advisors, market scanners and regime-dependent analytical systems.

**Installation**

Attach the indicator to any financial instrument and timeframe in MetaTrader 5. Sufficient historical data must be available for the ATR and percentile calculations.

No external custom indicators or DLL libraries are required.

The complete MQL5 source code is provided for educational and analytical purposes.

Suggestions, questions and constructive feedback are welcome.

Developed by Kito Market Systems.

Evidence Before Execution.
