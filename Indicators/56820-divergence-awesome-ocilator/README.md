# Divergence Awesome Ocilator

- **Catégorie** : Indicators
- **Auteur** : [Francisco Gomes Da Silva](https://www.mql5.com/en/users/franciscogomes5)
- **Publié** : 2025-06-11T11:56Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/56820
- **Fichiers** : `Divergence_Awesome_Ocilator.mq5`

> This MQL5 custom indicator detects divergences between price action and the Awesome Oscillator (AO), signalling potential market reversals or continuations. It plots buy/sell arrows on the chart, displays the AO as a histogram, and draws trendlines to highlight divergences.

## Description

This MQL5 code is a custom indicator designed to detect and visualise **divergences** between price action and the **Awesome Oscillator (AO)**. Divergences occur when the price movement and the oscillator movement are not aligned, often signalling potential reversals or continuations in the market. The indicator plots buy/sell signals, a histogram of the AO, and trendlines to highlight these divergences.

[![divergence from buying](https://c.mql5.com/18/160/divergence-awesome-ociltator-buying__1.jpg "divergence from buying")](https://c.mql5.com/18/160/divergence-awesome-ociltator-buying.jpg "https://c.mql5.com/18/160/divergence-awesome-ociltator-buying.jpg")

[![](https://c.mql5.com/18/160/divergence-awesome-ociltator__1.jpg)](https://c.mql5.com/18/160/divergence-awesome-ociltator.jpg "https://c.mql5.com/18/160/divergence-awesome-ociltator.jpg")

---

### **Key Features of the Indicator:**

1. **Divergence Detection**:

   * Detects **bullish divergences** (price makes lower lows while AO makes higher lows).
   * Detects **bearish divergences** (price makes higher highs while AO makes lower highs).
2. **Visualisation**:

   * **Buy/Sell Arrows**: Plots arrows on the chart to indicate potential buy or sell signals based on divergences.
   * **Histogram**: Displays the Awesome Oscillator (AO) values as a histogram.
   * **Trendlines**: Draws trendlines on the chart to highlight the divergences between price and AO.
3. **Custom Buffers**:

   * Uses four buffers to store data:
     + BuyBuffer and SellBuffer for buy/sell signals.
     + HistogramBuffer for AO values.
     + PointsCounterBuffer to track aligned points for divergence confirmation.
4. **Dynamic Trendline Drawing**:

   * Uses CChartObjectTrend to dynamically draw trendlines on the chart for price and AO.
5. **Crossing Check**:

   * Includes a function ( CheckCrossing ) to verify if the price or AO crosses a trendline, which helps confirm or invalidate a divergence.
6. **Interpolation**:

   * Uses linear interpolation ( CalculateIntermediateValue ) to calculate intermediate values between two points, which is used to check for crossings.

---

### **How it works:**

1. **Initialisation**:

   * The OnInit() function sets up the indicator buffers, assigns properties (e.g., colours, styles), and initializes the Awesome Oscillator (AO) handle.
2. **Main Calculation**:

   * The OnCalculate() function processes price and AO data to detect divergences:
     + Identifies **bottoms** (lower lows) and **tops** (higher highs) in both price and AO.
     + Checks for divergences by comparing price and AO trends.
     + Plots buy/sell signals and draws trendlines when a divergence is confirmed.
3. **Divergence Confirmation**:

   * Uses conditions like IsBullishTrend and IsBearishTrend to confirm divergences.
   * Ensures no crossing occurs between the price and AO trendlines to validate the divergence.
4. **Dynamic Updates**:

   * The indicator dynamically updates with each new bar, recalculating divergences and redrawing trendlines as needed.

---

### **Key Functions:**

1. **IsBottom() and IsTop()** :

   * Detect local minima (bottoms) and maxima (tops) in an array (price or AO).
2. **CheckCrossing()** :

   * Checks if the price or AO crosses a trendline, which can invalidate a divergence.
3. **CalculateIntermediateValue()** :

   * Calculates intermediate values using linear interpolation for trendline analysis.
4. **AddUniqueCoordinates()** :

   * Ensures unique coordinates are added to the array for trendline drawing.
5. **TotalAligned()** :

   * Counts the number of aligned points to confirm divergence strength.

---

### **Usage:**

* This indicator is useful for traders who rely on divergence strategies to identify potential reversals or continuations in the market.
* It provides visual cues (arrows, trendlines, and histograms) to help traders make informed decisions.

---

### **Example Scenario:**

* If the price is making **lower lows** (bearish), but the AO is making **higher lows** (bullish), a **bullish divergence** is detected. The indicator will plot a **buy arrow** and draw trendlines to highlight the divergence.
* Conversely, if the price is making **higher highs** (bullish), but the AO is making **lower highs** (bearish), a **bearish divergence** is detected. The indicator will plot a **sell arrow** and draw trendlines.

---

### **Technical Details:**

* **Platform**: MetaTrader 5 (MT5).
* **Language**: MQL5.
* **Dependencies**: Uses the Awesome Oscillator ( iAO ) for calculations.
* **Custom Objects**: Utilises CChartObjectTrend for drawing trendlines and CArrayInt for managing arrays of coordinates.

---

This indicator is a powerful tool for traders who want to automate divergence detection and visualisation, saving time and improving accuracy in their trading strategies.
