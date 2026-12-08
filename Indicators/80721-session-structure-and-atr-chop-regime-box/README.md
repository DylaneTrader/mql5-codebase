# Session Structure and ATR Chop Regime Box

- **Catégorie** : Indicators
- **Auteur** : [Ngoc Bich Dao](https://www.mql5.com/en/users/jinsimple)
- **Publié** : 2026-12-08T01:38Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80721
- **Fichiers** : `HarvesterSessionATRBox.mq5`

> Lightweight, non-repainting MetaTrader 5 chart indicator plotting Asia, London, and New York session high/low range boxes alongside a real-time H1 ATR(6)/ATR(48) volatility compression and ADX(14) chop regime HUD.

## Description

**Session Structure & ATR Chop Regime Box** is a lightweight, non-repainting MetaTrader 5 chart indicator that plots institutional **Asia, London, and New York session high/low range boxes** alongside a real-time **H1 ATR Volatility Compression & ADX Chop Regime HUD**.

### Mathematical Logic & Regime Classification

Intraday breakout and trend traders on **XAUUSD**, **USDJPY**, and major FX pairs frequently suffer whipsaw losses when entering at session boundaries during dead volatility compression. This indicator combines two objective multi-timeframe filters computed on confirmed closed H1 bars:

* **Volatility Expansion Ratio:** Compares fast H1 volatility ATR(6) against baseline 48-hour volatility ATR(48) ( Ratio = ATR\_Fast / ATR\_Slow ).
* **Directional Trend Strength:** Evaluates H1 ADX(14) against a configurable chop threshold (default 16.0 ).
* **Three Live Visual States:**
  + **CHOP / COMPRESSED (Amber):** ATR(6)/ATR(48) < 0.65 or H1 ADX(14) < 16.0 — warns of low-energy sideways consolidation.
  + **NORMAL TREND-READY (Green):** Healthy structural volatility and directional participation.
  + **EXPANSION / HIGH-VOL (Cyan):** ATR(6)/ATR(48) >= 1.25 — strong institutional range expansion underway.

### Key Features & Inputs

* **Multi-Session Range Boxes (M15 Precision):** Automatically draws filled background rectangles and point-range labels for **Asia** (default 01:00–09:00 ), **London** ( 10:00–16:00 ), and **New York** ( 15:00–22:00 ) over the last N trading days (default 10 ).
* **Zero Repaint & Clean Object Lifecycle:** Updates cleanly once per M15 bar using closed H1 indicator buffers and removes all chart objects prefixed with HSAB\_ in OnDeinit() .
* **100% Native MQL5:** Zero external DLLs, zero subwindow clutter, compatible with all timeframes from M5 to H1.

### Chart Examples

![XAUUSD Expansion Ready Session Structure Box](https://c.mql5.com/18/563/SessionATRBox_01_XAUUSD_ExpansionReady__1.png)

Fig. 1. XAUUSD — Expansion / Trend-Ready Regime with Multi-Session Range Boxes

![XAUUSD Chop Compressed ATR Regime Warning](https://c.mql5.com/18/563/SessionATRBox_02_XAUUSD_ChopCompressed__1.png)

Fig. 2. XAUUSD — Amber Chop / Volatility Compression Warning HUD

![USDJPY Multi-Session Asia London New York Range Boxes](https://c.mql5.com/18/564/SessionATRBox_03_USDJPY_MultiSession_Boxes.png)

Fig. 3. USDJPY — Multi-Session Asia, London, and New York High/Low Boxes
