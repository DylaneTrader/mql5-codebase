# Envelope SAR

- **Catégorie** : Indicators
- **Auteur** : [Amarnath Kondiyan Mohan](https://www.mql5.com/en/users/amarfx)
- **Publié** : 2026-07-09T13:03Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/74734
- **Fichiers** : `EnvSAR.mq5`

> This indicator is a trend-momentum oscillator that tracks where price sits relative to its structural volatility channel using a normalized relationship between the Parabolic SAR and Envelopes.

## Description

[![EnvSAR](https://c.mql5.com/18/181/EnvSAR__2.jpg "EnvSAR")](https://c.mql5.com/18/181/EnvSAR__1.jpg "https://c.mql5.com/18/181/EnvSAR__1.jpg")

Here is exactly how it works and how to read it:The Core ConceptInstead of plotting lines directly on your price chart, this indicator calculates the distance between the current candle and the Parabolic SAR dot.

It then normalizes that distance by dividing it by the total width of the Envelope channel.$$Level = \frac{\text{Price} - \text{SAR}}{\text{Envelope Upper} - \text{Envelope Lower}}$$By using the Envelope width as a divisor, the indicator scales itself automatically. A value of 1.0 or -1.0 means the distance between price and the SAR is exactly equal to the total height of your Envelope channel.

How to Read the HistogramLime Bars (UpLevel / Bullish Momentum): Appears when the minimum of the open/close price is above the Parabolic SAR.

Higher green bars indicate aggressive upward acceleration, showing that price is rapidly pulling away from its trailing stop.Red Bars (DownLevel / Bearish Momentum): Appears when the maximum of the open/close price is below the Parabolic SAR. Deeper red bars mean strong downward momentum as price drops heavily below the trailing stop.

The Gaps / Blanks: When the Parabolic SAR flips or sits directly inside the body of the candle (violating the upLevel > 0 or downLevel < 0 conditions), the histogram will print an empty value, signaling a structural trend pivot or extreme market consolidation.What it is Best ForMeasuring Trend Strength: Instead of just knowing if the trend is up or down, the fixed grid lines (0.5, 1.5, 2.5) allow you to see if the trend is accelerating or dying out.Filtering False Breakouts: If price breaks out but the histogram fails to cross key structural levels (like 0.5), it warns you of a weak move.
