# Gold Donchian Breakout Channel (non-repainting, with HTF trend filter)

- **Catégorie** : Indicators
- **Auteur** : [Shipra Gupta](https://www.mql5.com/en/users/sgupta30)
- **Publié** : 2026-11-18T05:32Z
- **Mis à jour** : 2026-11-18T05:54Z
- **Source** : https://www.mql5.com/en/code/79728
- **Fichiers** : `GoldDonchianChannel.mq5`

> Donchian channel of the N bars before each bar, midline and confirmed breakout arrows that never repaint. Optional D1 EMA-slope filter shows only breakouts in the higher-timeframe trend. Alerts and push. Any symbol.

## Description

[![](https://c.mql5.com/18/561/01_main_xauusd__1.png)](https://c.mql5.com/18/561/01_main_xauusd.png)

## What it does

The indicator draws the highest high and lowest low of the **N bars before** each bar, plus the midline. When a bar **closes** beyond the channel for the first time, an arrow is placed on that bar.

* **Blue line:** upper channel. **Orange line:** lower channel. **Dotted:** midline.
* **Green ▲:** first close above the upper channel. **Red ▼:** first close below the lower channel.

With the trend filter on, an up-arrow is shown only while the D1 EMA is rising over the last *k* completed daily bars, and a down-arrow only while it is falling.

## Why it never repaints

[![](https://c.mql5.com/18/561/02_btcusd_h4__1.png)](https://c.mql5.com/18/561/02_btcusd_h4.png "https://c.mql5.com/18/561/02_btcusd_h4.png")

1. The channel of bar *i* uses bars *i−N … i−1* only, so the current bar can break it.
2. Arrows are written only for **closed** bars — the forming bar never shows one.
3. The higher-timeframe filter reads the **last completed** daily bar, so there is no look-ahead in the Strategy Tester either.

What you see in history is exactly what you would have seen live.

## Works on any market

[![](https://c.mql5.com/18/561/03_how_it_works__1.png)](https://c.mql5.com/18/561/03_how_it_works.png "https://c.mql5.com/18/561/03_how_it_works.png")

| Market | Timeframe | Period | Trend filter |
| --- | --- | --- | --- |
| XAUUSD swing | H1 | 120 (≈ one week) | D1 EMA 100 |
| XAUUSD position | H4 | 40–80 | D1 EMA 50 |
| BTCUSD | H1 / H4 | 60–160 | D1 EMA 50–100 |
| Indices | H1 | 80–120 | D1 EMA 100 |

## Inputs

[![](https://c.mql5.com/18/561/04_inputs__1.png)](https://c.mql5.com/18/561/04_inputs.png "https://c.mql5.com/18/561/04_inputs.png")

| Input | Default | Description |
| --- | --- | --- |
| Channel length | 120 | Bars in the channel |
| Filter by HTF EMA slope | true | Show only trend-direction breakouts |
| Trend timeframe | D1 | Timeframe of the filter |
| Trend EMA period | 100 | EMA length |
| EMA slope look-back | 3 | Completed HTF bars for the slope |
| Alert / Push | false | Notify on a new confirmed arrow |

## Using it from an EA

| Buffer | Content |
| --- | --- |
| 0 / 1 / 2 | Upper / lower / mid channel |
| 3 | Breakout up (price or EMPTY\_VALUE) |
| 4 | Breakout down (price or EMPTY\_VALUE) |

```
int h=iCustom(_Symbol,PERIOD_H1,"GoldDonchianChannel",120,true,PERIOD_D1,100,3,false,false);
double up[];
if(CopyBuffer(h,3,1,1,up)==1 && up[0]!=EMPTY_VALUE)
   Print("confirmed breakout on the last closed bar");
```

## Background

The author's research on XAUUSD M1 data from 2010 to 2026 found that H1/H4 Donchian breakouts in the direction of the D1 EMA trend, with wide ATR stops, were profitable across a broad parameter grid in- and out-of-sample. This indicator shows that signal on your chart; the full trading logic is explained in the author's MQL5 article on building a gold trend-breakout EA.

**Author:** [Shipra Gupta (SGupta30)](/en/users/sgupta30) · complete gold and Bitcoin breakout EAs are in the author's Market profile.
