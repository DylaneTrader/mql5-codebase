# Bollinger Bands Crossover Signals

- **Catégorie** : Indicators
- **Auteur** : [Abderrahmane Benali](https://www.mql5.com/en/users/dahmi_benali)
- **Publié** : 2025-08-08T01:54Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/62377
- **Fichiers** : `Bollinger_Band_Signal.mq5`

> Indicator Description Bollinger Bands Crossover Signals Name: Bollinger Bands Crossover Signals Version: 1.1 Author: BENALI Link: https://www.mql5.com/en/users/dahmi_benali

## Description

### 

### 

### **Overview**

This custom indicator combines **Bollinger Bands** with clear **Buy/Sell arrows** on the chart.  
It automatically detects when the price **crosses above the lower band** or **below the upper band** and plots arrows accordingly.  
The goal is to help traders quickly identify **potential reversal points** at the edges of market volatility.

---

### **How It Works**

* The indicator calculates **Bollinger Bands** using the built-in iBands function.
* **Buy Signal (Blue Arrow)** → when the price closes **below the lower band** on the previous candle, then closes **above it** on the next candle.
* **Sell Signal (Red Arrow)** → when the price closes **above the upper band** on the previous candle, then closes **below it** on the next candle.
* Signals appear **only once per direction** until an opposite signal is triggered, avoiding repeated arrows in the same move.
* The **Bollinger Bands** can be displayed or hidden according to user preference.

---

### **Indicator Features**

* **Clear Buy/Sell Arrows** directly on the chart.
* **Optional display** of Upper, Middle, and Lower Bollinger Bands.
* Works on **all symbols** and **timeframes**.
* Uses **non-repainting** logic (signals are confirmed after candle close).
* Easy to customize parameters.

---

### **Input Parameters**

| Parameter | Description |
| --- | --- |
| **BB\_Period** | Number of bars used for Bollinger Bands calculation (default: 20). |
| **BB\_Deviation** | Standard deviation multiplier for the bands (default: 2.0). |
| **BB\_Price** | Applied price for Bollinger Bands (Close, Open, High, Low, etc.). |
| **Show\_BBands** | If true , displays Bollinger Bands on the chart; if false , hides them. |

---

### **Usage Example**

1. **Attach** the indicator to your chart.
2. Set **BB\_Period** and **BB\_Deviation** according to your trading style.
3. Watch for **blue arrows** near the lower band (potential buys) and **red arrows** near the upper band (potential sells).
4. Combine with other confirmations such as **trend filters** or **candlestick patterns** for higher accuracy.

---

### **Trading Tips**

* Works well in **sideways or ranging markets** where price often touches Bollinger Bands.
* In **strong trending markets**, consider using it with a trend filter (e.g., moving averages) to avoid counter-trend signals.
* Always test settings on your preferred symbol and timeframe.

---

### **Screenshot**

[![Photo](https://c.mql5.com/18/166/Screenshot_2025-08-08_115206__3.png "Photo")](https://c.mql5.com/18/166/Screenshot_2025-08-08_115206__2.png "https://c.mql5.com/18/166/Screenshot_2025-08-08_115206__2.png")

---

### **📜 Disclaimer**

This indicator is a **technical analysis tool** and does not guarantee profits.  
Use it together with proper **risk management** and other trading strategies.
