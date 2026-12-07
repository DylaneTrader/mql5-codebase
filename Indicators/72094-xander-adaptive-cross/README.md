# XANDER Adaptive Cross

- **Catégorie** : Indicators
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-04-19T11:11Z
- **Mis à jour** : 2026-10-25T10:24Z
- **Source** : https://www.mql5.com/en/code/72094
- **Fichiers** : `XANDER_Adaptive_Cross.mq5`

> Adaptive moving average crossover indicator for MT5. A range aware fast line and an efficiency aware slow line, color coded bias and arrows on each cross. Gold, forex and indices. Updated October 2026 (v1.2). Open source code.

## Description

![](https://c.mql5.com/18/560/xpro_adaptive_cross.png)

Two moving averages that change speed with the market instead of using a fixed period. The fast line speeds up when price sits at the edge of its recent high to low range and slows down in the middle of it. The slow line follows the efficiency ratio, so it reacts in clean trends and stays flat in noise. Works the same on Gold (XAUUSD), forex pairs and indices.

Both lines share one color state: green and gold when the fast line is above the slow one, red and orchid when it is below. Every change of state prints an arrow on the bar where the cross happened, below the candle for a bullish cross and above it for a bearish one. Values are calculated on closed and live bars with the same formula, so what you see in history is what the indicator draws in real time.

It is a trend reading tool, not a complete strategy. Adaptive lines cut lag in trends but they still cross several times in a tight range, so combine the arrows with structure, a higher timeframe bias or your own filter before taking a trade.

**Update v1.2 (October 2026):** header and documentation rewritten, link to my MQL5 channel for updates, range cache reset on full recalculation so the lines redraw cleanly after a timeframe change. Calculation unchanged.

### Settings

* **Adaptive Period**: lookback for the range of the fast line and for the efficiency ratio of the slow line, default 14.
* **Applied Price**: close by default, any standard price type works.
* **Fast Smoothing Period** and **Slow Smoothing Period**: the fastest and slowest speed the lines can reach, 2 and 30 by default.
* **Efficiency Curve Power**: how strongly the slow line reacts to the efficiency ratio, default 2.0. Higher values make it calmer in noise.

### How to install

Download the .mq5 file, open MetaEditor (F4 in MetaTrader 5), place it in MQL5\Indicators and compile it with F7. Back in the terminal it appears in the Navigator under Indicators, drag it onto any chart. You can also open it from MetaEditor in the Code Base tab with one click. The indicator cleans the chart on load and restores your chart settings when you remove it.

### Make it yours

Run it on XAUUSD, EURUSD, GBPUSD, US30 or NAS100 and compare M15, H1 and H4. The arrow buffers are plain data buffers, so an EA can read them with iCustom and CopyBuffer to trade the crosses. Natural extensions are a higher timeframe filter, an ADX threshold, Smart Money Concepts zones or support and resistance levels to keep only the crosses that matter, and alerts on new arrows.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. New versions and new tools are announced first on my MQL5 channel: [https://www.mql5.com/en/channels/xander](https://www.mql5.com/en/channels/xander "https://www.mql5.com/en/channels/xander"). Questions, suggestions and your own backtests are welcome in the Xander Lab group: [https://www.mql5.com/en/messages/02eec85e4364dd01](https://www.mql5.com/en/messages/02eec85e4364dd01 "https://www.mql5.com/en/messages/02eec85e4364dd01"). More tools on my profile: [https://www.mql5.com/en/users/09151993a](https://www.mql5.com/en/users/09151993a "https://www.mql5.com/en/users/09151993a")

Related: [XANDER Pulse Candles](https://www.mql5.com/en/code/71816 "https://www.mql5.com/en/code/71816"), [Basket Pair Closer](https://www.mql5.com/en/code/78799 "https://www.mql5.com/en/code/78799"), [XANDER Grid XAUUSD](https://www.mql5.com/en/code/71776 "https://www.mql5.com/en/code/71776").

### Changelog

v1.2 (2026-10-25): documentation and header update, MQL5 channel link, range cache reset on full recalculation.  
v1.1 (2026-04-19): distinct color palettes for the two lines.  
v1.0 (2026-04-19): initial release.
