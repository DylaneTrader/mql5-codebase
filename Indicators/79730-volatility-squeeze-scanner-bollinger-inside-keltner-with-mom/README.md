# Volatility Squeeze Scanner — Bollinger inside Keltner, with momentum histogram

- **Catégorie** : Indicators
- **Auteur** : [Shipra Gupta](https://www.mql5.com/en/users/sgupta30)
- **Publié** : 2026-11-18T05:33Z
- **Mis à jour** : 2026-11-18T05:57Z
- **Source** : https://www.mql5.com/en/code/79730
- **Fichiers** : `SqueezeScanner.mq5`

> Shows when volatility is compressed (Bollinger Bands inside the Keltner Channel) and which way it releases. Red dots = squeeze on, green = released, four-colour momentum histogram. Wilder ATR, closed bars, no repaint.

## Description

[![](https://c.mql5.com/18/561/01_main_btcusd_h4__1.png)](https://c.mql5.com/18/561/01_main_btcusd_h4.png "https://c.mql5.com/18/561/01_main_btcusd_h4.png")

## The idea

Volatility clusters. Quiet periods are followed by expansions, and the switch is often sudden. The scanner measures compression by comparing two volatility envelopes around the same 20-bar average:

| Envelope | Measures |
| --- | --- |
| Bollinger Bands (2 σ) | Standard deviation of closes |
| Keltner Channel (1.5 × ATR) | Average true range |

When the Bollinger Bands fit **inside** the Keltner Channel, price is unusually calm for its normal range: a squeeze.

## Reading the scanner

[![](https://c.mql5.com/18/561/02_xauusd__1.png)](https://c.mql5.com/18/561/02_xauusd.png "https://c.mql5.com/18/561/02_xauusd.png")

| Element | Meaning |
| --- | --- |
| Red dot | Squeeze on: volatility compressed |
| Green dot | Squeeze released |
| Bright green bar | Upward momentum, increasing |
| Pale green bar | Upward momentum, fading |
| Bright red bar | Downward momentum, increasing |
| Pale red bar | Downward momentum, fading |

The momentum value is the close minus the average of the Donchian midline and the SMA. It tells you which way the release is going.

## On gold

[![](https://c.mql5.com/18/561/03_reading_the_signal__1.png)](https://c.mql5.com/18/561/03_reading_the_signal.png "https://c.mql5.com/18/561/03_reading_the_signal.png")

Gold's large moves of the last decade — the 2019 breakout and the 2024 rally — both started from long compression phases. In the author's research, long-only H4 squeeze breakouts on XAUUSD with a D1 uptrend filter and stops of **3 ATR or wider** had the best profit factor of all engines tested. Tighter stops (2.5 ATR) broke the edge, because squeeze breakouts often retest the breakout level first.

## Inputs

| Input | Default | Description |
| --- | --- | --- |
| Length | 20 | BB, KC and momentum length |
| Bollinger multiplier | 2.0 | Standard deviations |
| Keltner ATR multiplier | 1.5 | ATR multiple |
| Alert when squeeze fires | false | Alert on the first closed bar after a squeeze |

## Using it from an EA

```
int h=iCustom(_Symbol,PERIOD_H4,"SqueezeScanner",20,2.0,1.5,false);
double dot[];
if(CopyBuffer(h,3,1,6,dot)==6)          // colour index of the last 6 closed bars
  {
   bool recent_squeeze=false;
   for(int i=0;i<6;i++) if(dot[i]==0) recent_squeeze=true;   // 0 = squeeze on
  }
```

| Buffer | Content |
| --- | --- |
| 0 / 1 | Momentum / colour index (0,1 up · 2,3 down) |
| 2 / 3 | Dot / colour index (0 squeeze · 1 released) |
| 5 | Squeeze flag (calculation buffer) |

## Implementation notes

* ATR uses Wilder smoothing (RMA), as most charting platforms do.
* Incremental calculation with prev\_calculated ; light enough for many charts at once.

**Author:** [Shipra Gupta (SGupta30)](/en/users/sgupta30) · squeeze-based Expert Advisors for gold and Bitcoin are in the author's Market profile.
