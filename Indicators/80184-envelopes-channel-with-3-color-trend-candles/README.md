# Envelopes Channel with 3-Color Trend Candles

- **Catégorie** : Indicators
- **Auteur** : [Roman Yablonskiy](https://www.mql5.com/en/users/romanolegov)
- **Publié** : 2026-11-28T15:17Z
- **Mis à jour** : 2026-11-28T15:21Z
- **Source** : https://www.mql5.com/en/code/80184
- **Fichiers** : `EnvelopesColorCandles.mq5`

> Конверты скользящих с раскраской свечей для mt5

## Description

**Envelopes Trend Candles.**

**Filter out market noise and spot true breakouts at a glance.**

![](https://c.mql5.com/18/562/2026-11-28175201_d2s.png)

**Envelopes Trend Candles**  transforms the classic Envelopes channel into an intuitive, visual trend-filtering system. Instead of forcing you to constantly track whether price closes inside or outside the bands, the indicator dynamically repaints chart candles into three distinct color states based on real-time market momentum.

**How It Works**

* **Neutral / Consolidation Zone (Gray):**  Candles closing *between*  the upper and lower Envelopes bands are painted gray, visually signaling sideways chop and helping you stay out of low-probability flat markets.
* **Bullish Breakout / Uptrend (Green):**  Candles closing *above*  the upper band turn bright green, highlighting strong upward momentum.
* **Bearish Breakout / Downtrend (Red):**  Candles closing *below*  the lower band turn red, indicating sustained selling pressure.

**Key Features**

* **Instant Visual Clarity:**  Eliminates emotional reactions to minor counter-trend pullbacks inside a strong move.
* **Fully Customizable Envelopes Engine:**  Supports all standard MetaTrader 5 moving average methods (SMA, EMA, SMMA, LWMA) and applied price types.
* **Clean Chart Option:**  Includes a toggle to hide the channel lines ( Show channel bands = false ), leaving only the clean 3-color candle structure on your chart.
* **Lightweight & Fast:**  Built using native MQL5 buffers for zero lag and smooth multi-chart performance.

**Input Parameters**

* **Moving average period**  — Lookback period for the central moving average (default: 20 ).
* **Horizontal shift**  — Shifts the indicator forward or backward in bars (default: 0 ).
* **Smoothing method**  — MA calculation type ( SMA , EMA , SMMA , LWMA ).
* **Applied price**  — Price source used for band calculations (default: Close ).
* **Deviation in percent (%)**  — Channel width as a percentage from the central MA (default: 0.10% ).
* **Show channel bands**  — Toggle visibility of the upper and lower dotted lines ( true / false ).

**Quick Setup Tip**

For the cleanest visual experience, press F8 on your chart -> **Colors**  tab, and set *Bar Up* , *Bar Down* , *Bull Candle* , and *Bear Candle*  to **None**  so the standard terminal candles do not overlap with the indicator's 3-color candles.
