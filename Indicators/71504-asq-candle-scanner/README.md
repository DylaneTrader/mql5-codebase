# ASQ Candle Scanner

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-04-06T08:49Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/71504
- **Fichiers** : `ASQ_CandleScanner.mq5`

> On-chart candle analysis indicator with structure tags, sentiment, and trend arrows for MetaTrader 5.

## Description

Every candle tells a story. ASQ Candle Scanner reads it for you — tagging liquidity sweeps, breaks of structure, fair value gaps, reversal patterns, and inside bars directly on your chart. Non-repaint: only fully closed candles are analyzed. Multi-candle lookback shows you the last N bars at a glance.

[![features](https://c.mql5.com/18/178/ASQ_CandleScanner_Screenshot2_Features__1.png "features")](https://c.mql5.com/18/178/ASQ_CandleScanner_Screenshot2_Features.png "https://c.mql5.com/18/178/ASQ_CandleScanner_Screenshot2_Features.png")

FEATURES:

- 5 structure tags detected on every closed candle:

— BOS (Break of Structure): strong body closes beyond previous high/low

— LQ (Liquidity Sweep): wick beyond previous H/L but close inside — trapped traders

— FVG (Fair Value Gap): price gap between candle and 2-back — imbalance zone

— REV (Reversal): pin bar (body < 30% of range, wick > 2x body) or engulfing candle (body > 1.3x previous)

— IB (Inside Bar): current high/low completely within previous candle — compression before breakout

- Trend direction arrows — bullish (up), bearish (down), neutral (dot). Color-coded green/red/amber

- Buyer vs seller sentiment — percentage split based on close position within the range

- Momentum strength — Strong/Moderate/Weak/Indecisive based on body-to-range ratio

- Multi-candle lookback — analyze and tag the last 1-20 candles (configurable). Latest candle gets larger arrows

- Optional prediction bubble with directional probability

- Clean mode — arrows only, no tags or text

- Non-repaint guarantee — only closed candles are analyzed, never the current forming candle

[![chart](https://c.mql5.com/18/178/ASQ_CandleScanner_Screenshot1_Chart__1.png "chart")](https://c.mql5.com/18/178/ASQ_CandleScanner_Screenshot1_Chart.png "https://c.mql5.com/18/178/ASQ_CandleScanner_Screenshot1_Chart.png")

Drop on any chart, any timeframe. Works on forex, gold, indices, crypto — anything with OHLC data.

Single file, zero dependencies. 288 lines of production MQL5.
