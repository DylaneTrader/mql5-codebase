# JONY ISLAM  EMA Cluster Signals with Entry SL TP  MTF Panel

- **Catégorie** : Indicators
- **Auteur** : [Jony Islam](https://www.mql5.com/en/users/mk10my)
- **Publié** : 2026-11-16T04:39Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79617
- **Fichiers** : `JONY_ISLAM.mq5`

> JONY ISLAM EMA Cluster Signals is a technical indicator that plots a 4-EMA cluster cloud to identify trend direction. It generates Buy/Sell arrow signals and automatically calculates Entry, Stop Loss, and TP1-TP3 levels using ATR. It also features a built-in Multi-Timeframe (M1-W1) trend panel.

## Description

**JONY ISLAM EMA Cluster Signals with Entry SL TP MTF Panel**

**Overview:**  
This indicator is designed to help traders catch trend continuations and reversals using an EMA cluster cloud. By analyzing the alignment of four Exponential Moving Averages (Fast, Mid, Slow, and Trend), it filters out market noise and provides precise Buy and Sell signals.

Upon generating a signal, the indicator automatically calculates and draws the Entry price, Stop Loss, and three Take Profit levels (TP1, TP2, TP3) based on the Average True Range (ATR). It also includes a convenient multi-timeframe dashboard to check the overall market bias at a glance.

[![JONY ISLAM](https://c.mql5.com/18/561/Screenshot_2__1.png "JONY ISLAM")](https://c.mql5.com/18/561/Screenshot_2.png "https://c.mql5.com/18/561/Screenshot_2.png")

**How It Works:**

* **The Cloud:** The indicator plots 4 EMAs (5, 10, 21, 55 by default). A bullish trend is confirmed when the EMAs are perfectly aligned upwards (Fast > Mid > Slow > Trend).
* **Signals:** A BUY arrow is generated when the price closes above the Mid EMA during a bullish alignment, provided the price is not over-extended (filtered by ATR). SELL signals work in the exact opposite way.
* **Risk Management:** Once a signal appears, the indicator calculates the risk using ATR and plots visual horizontal lines for Stop Loss and multiple Take Profit targets.
* **MTF Panel:** A top-right panel displays the trend direction across 8 timeframes (M1 to W1) to help traders align their trades with higher timeframe momentum.

**Input Parameters:**

* **EMA Cluster Settings:** Adjust the periods for Fast (5), Mid (10), Slow (21), and Trend (55) EMAs.
* **ATR Period:** Period for the ATR used to calculate Stop Loss and Targets (Default: 14).
* **SL\_ATR\_Mult:** Multiplier for the Stop Loss distance (Default: 1.5).
* **TP1/TP2/TP3\_RR:** Risk-to-Reward ratios for the Take Profit levels (Default: 1.0, 2.0, 3.0).
* **MaxExtensionATR:** Prevents signals if the price is too far from the Slow EMA (Default: 3.0).
* **ShowLevels / ShowPanel:** Toggle the Entry/SL/TP lines and the MTF dashboard on or off.
* **AlertsOn:** Enable or disable pop-up alerts for new signals.

[![JONY ISLAM](https://c.mql5.com/18/561/Screenshot_1__2.png "JONY ISLAM")](https://c.mql5.com/18/561/Screenshot_1__1.png "https://c.mql5.com/18/561/Screenshot_1__1.png")  

**Usage Recommendations:**

* Attach the indicator to any chart and timeframe.
* Wait for the BUY/SELL arrow to appear on a **closed candle**.
* Use the recommended Entry, SL, and TP levels provided by the indicator lines.
* Check the MTF panel to ensure the signal aligns with the higher timeframe trend (e.g., taking a BUY signal on M15 when H1 and H4 are bullish).

**Author:**  
JONY ISLAM

**Recommended Products by the Author:**

* Algonix Ultra Scalper EA: [https://www.mql5.com/en/market/product/169204](/en/market/product/169204)
* Swing Breakout PRO: [https://www.mql5.com/en/market/product/194637](/en/market/product/194637)
