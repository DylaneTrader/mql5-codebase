# Squeeze Momentum: Bollinger Bands Inside Keltner Channel

- **Catégorie** : Indicators
- **Auteur** : [Theophilus Adebomi Adeniyi](https://www.mql5.com/en/users/adeniyisaliucharles)
- **Publié** : 2026-11-19T09:40Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79790
- **Fichiers** : `SqueezeMomentum.mq5`

> Squeeze Momentum indicator: detects periods of volatility compression, when the Bollinger Bands move inside the Keltner Channel, and shows the direction and strength of the momentum that builds up during and after the squeeze.

## Description

### Squeeze Momentum: Bollinger Bands Inside Keltner Channel

### The idea behind it

Markets alternate between quiet and active phases. A long quiet phase is often followed by a sharp move, but the direction of that move is not known in advance. The squeeze concept finds the quiet phase objectively by comparing two volatility envelopes:

* **Bollinger Bands** are based on the *standard deviation* of closing prices. They narrow quickly when closes cluster together.
* **Keltner Channel** is based on the *average range* (True Range) of the bars. It reacts more slowly and stays comparatively wide.

When the Bollinger Bands are completely inside the Keltner Channel, volatility has contracted to an unusually low level: the market is "squeezed". When the bands move back outside the channel, the squeeze is released and a directional move often follows.

To estimate the likely direction, the indicator also plots a momentum histogram: the linear regression of the distance between the close and the mid-line (the average of the middle of the highest-high/lowest-low range and the simple moving average of the close). Positive values mean that price is above its mid-line, negative values that it is below.

### How to interpret it

* **Dots on the zero line** show the squeeze state of every bar: **squeeze ON** (Bollinger Bands inside the Keltner Channel; default color red), **squeeze OFF** (Bollinger Bands outside the channel; default color lime) and **neither** (default color gray; one band is inside and the other outside).
* **Histogram** – the momentum. Above zero: bullish bias; below zero: bearish bias. Four colors show whether the momentum is strengthening or weakening: positive and rising (lime) / positive and falling (green), negative and falling (red) / negative and rising (maroon). In the black & white figure the strengthening bars are drawn bright and the weakening bars dim.
* **Release of the squeeze** – the first bar after a series of "ON" dots is the potential signal. The sign and the direction of the histogram at that moment suggest the side of the move.
* **Duration** – the longer the squeeze lasts, the more energy is considered to be stored. The info label shows the number of consecutive squeeze bars.
* **Info label** (upper-left of the subwindow) – squeeze state of the current bar (ON with the bar count, OFF or none) and the current momentum value.
* **Alert** (optional) – when enabled, an alert appears when a squeeze is released on a closed bar, together with the side of the momentum (bullish or bearish).

![](https://c.mql5.com/18/561/SqueezeMomentum_fig1.png)

*Fig. 1. Squeeze Momentum below an M15 chart: a squeeze (white dots on the zero line) during the consolidation and the momentum histogram after its release; black & white image per Code Base image guidelines (colors are configurable).*

### External variables (inputs)

| Input | Default | Purpose |
| --- | --- | --- |
| InpBBLength | 20 | Period of the Bollinger Bands (2 or more). |
| InpBBMult | 2.0 | Standard deviation multiplier of the Bollinger Bands; must be greater than zero. |
| InpKCLength | 20 | Period of the Keltner Channel and of the momentum calculation (2 or more). |
| InpKCMult | 1.5 | Range multiplier of the Keltner Channel; must be greater than zero. Smaller values make a squeeze rarer and more significant. |
| InpUseTrueRange | true | Channel width: true uses the True Range of the bars, false uses the simple High−Low range. |
| InpAlert | false | Shows an alert when a squeeze is released on a closed bar. |
| InpShowInfoLabel | true | Shows the label with the squeeze state and the momentum value. |
| InpLabelColor | clrSilver | Color of the info label. |

The colors of the histogram and of the dots can be changed on the "Colors" tab of the indicator properties.

### Recommended use

* **Symbols and timeframes:** works on any symbol and timeframe. Squeezes are most meaningful on liquid instruments and on M15–H4; on very low timeframes they are frequent and noisy.
* **Trading context:** the indicator shows *when* volatility is compressed and *which side* the momentum favors. It does not give entries by itself: many traders wait for the release of the squeeze and for confirmation by price (a breakout of the range) before acting, and place protective stops according to their own risk rules.
* **Caveats:** a squeeze can be released without a significant move or in the direction opposite to the momentum, and a release can be followed by a false start. The momentum is a smoothed value and lags; the last bar changes with every tick, so the dot and the last histogram bar can change before the bar closes. For this reason the alert is evaluated on closed bars only.
* **Parameters:** the classic settings are 20/2.0 for the Bollinger Bands and 20/1.5 for the Keltner Channel. Using a different multiplier for the Keltner Channel (for example 1.0 or 2.0) changes how often squeezes appear.
* **Calculation:** the indicator uses closing prices and simple averages. After the first full calculation only the forming bar and new bars are recalculated, and each bar needs only a short window of previous bars.
* **Account types:** the indicator does not trade and works identically on netting and hedging accounts.
* The info label is created in the indicator subwindow with a unique prefix and is removed when the indicator is deleted or reinitialized.
