# Trend Equilibrium Indicator TrendEQ

- **Catégorie** : Indicators
- **Auteur** : [Simon Draxler](https://www.mql5.com/en/users/faimons)
- **Publié** : 2025-01-12T17:34Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/54846
- **Fichiers** : `TrendEQ.mq5`

> The Trend Equilibrium Indicator TrendEQ dynamically analyzes market movements by combining momentum and volatility. By scaling momentum with the markets volatility, the TrendEQ provides a reliable measure of trend strength and direction.

## Description

[![](https://c.mql5.com/18/158/XAUUSDH1__10.png)](https://c.mql5.com/18/158/XAUUSDH1__9.png "https://c.mql5.com/18/158/XAUUSDH1__9.png")

**Settings and Parameters**

#### **General Parameters**

* **Momentum Period**  
  The number of candles used to calculate momentum.  
  *Recommended value:* 14  
  *(The higher the value, the smoother the curve, but with a lag.)*
* **Volatility Period**  
  The number of candles used to calculate volatility.  
  *Recommended value:* 14
* **Scaling Factor**  
  The scaling factor adjusts the indicator calculation to produce a readable curve.  
  *Default value:* 100000

#### **Thresholds**

* **Overbought Level**  
  The value above which the market is considered overbought.  
  *Default value:* 100.0
* **Oversold Level**  
  The value below which the market is considered oversold.  
  *Default value:* -100.0

---

### **Functions**

1. **Trend Determination:**

   * Positive values: Indicate upward momentum (bullish trend).
   * Negative values: Indicate downward momentum (bearish trend).
2. **Volatility Adjustment:**  
   The indicator dynamically adjusts momentum calculations based on current market volatility, providing more accurate and timely signals.
3. **Overbought/Oversold Signals:**

   * **Overbought:** Indicates the price might soon correct.
   * **Oversold:** Indicates the price might soon recover.
