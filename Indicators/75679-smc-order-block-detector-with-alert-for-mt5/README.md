# SMC Order Block Detector with Alert for MT5

- **Catégorie** : Indicators
- **Auteur** : [Ahmad Arju Sholeh](https://www.mql5.com/en/users/arju0612_)
- **Publié** : 2026-08-04T17:28Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/75679
- **Fichiers** : `SMC_Order_Block_Detector.mq5`

> The SMC Order Block Detector indicator features an Advanced Smart Money Concepts (SMC) Order Block (OB) Engine inspired by the TradingHub 3.0 methodology. It is specifically engineered to automatically detect, track, and manage institutional Order Blocks with high precision on MetaTrader 5. A key highlight of this indicator is its Smart Overlap Management: when new Order Blocks form and overlap with existing active zones, the algorithm intelligently evaluates their Fair Value Gap (FVG) sizes. It automatically filters out and deactivates weaker or redundant zones, ensuring that only the highest-probability institutional levels remain on your chart.

## Description

[![](https://c.mql5.com/18/181/Cuplikan_layar_2026-08-04_234014__1.png)](https://c.mql5.com/18/181/Cuplikan_layar_2026-08-04_234014.png "https://c.mql5.com/18/181/Cuplikan_layar_2026-08-04_234014.png")

### **Technical Workflow & Architecture**

This indicator operates on an event-driven and sequential calculation pipeline inside the OnCalculate and OnTimer functions. Below is the step-by-step execution flow:

#### **1. Initialization ( OnInit )**

* Sets chart digits precision dynamically using \_Digits .
* Clears any legacy drawing objects prefixed with "SMC\_OB\_" to ensure a clean slate.
* Initializes global variables, structural validation buffers, and state tracking arrays.

#### **2. Historical Iteration & Optimization ( OnCalculate Loop)**

* The engine loops through historical rates starting from prev\_calculated - 1 to ensure efficient incremental updates without reprocessing the entire chart history.
* **Price Filter Optimization:** To save CPU cycles, the loop evaluates whether current price action exceeds prev\_valid\_high or prev\_valid\_low . If price stays within boundaries, minor updates are skipped.

#### **3. Pivot & Structure Tracking ( ValidBar Struct)**

* Utilizes a rolling 3-bar structural window ( vb1 , vb2 , vb3 ) to track swing points dynamically using absolute timestamps ( datetime ) rather than volatile bar indices. This guarantees absolute positioning stability across terminal reloads and timeframe switches.

#### **4. Order Block Detection & Filtering Logic**

* **Bullish OB:** Identified when a lower low ( vb2.l < vb3.l ) is followed by an impulsive displacement breaking above vb2.h ( vb0.l > vb2.h ), leaving a measurable Fair Value Gap ( fvg\_size ).
* **Bearish OB:** Identified when a higher high ( vb2.h > vb3.h ) is followed by a displacement breaking below vb2.l ( vb0.l < vb2.h ).
* **Overlap & Nested Filtering:** When a new OB forms inside an existing zone, the engine compares their FVG sizes and automatically deactivates the weaker/smaller block.

#### **5. Mitigation Management**

* Continuously scans historical and live bars against active OB boundaries.
* Supports dual mitigation modes:

  + **Mitigation by Body:** Deactivates the OB if a candle closes beyond its opposite boundary.
  + **Mitigation by Wick:** Deactivates the OB the moment a wick penetrates the boundary.

#### **6. Real-Time Tick Engine & Alert Mechanism**

* On every incoming tick ( rates\_total > 1 ), the engine monitors the live bar ( rates\_total - 1 ) using the real-time Bid price ( SymbolInfoDouble ).
* Checks for price crossings against active Bullish and Bearish OB zones.
* Incorporates a **bar-based cooldown filter** ( InpAlertCooldownBars ) to prevent duplicate alert spam when price lingers inside an OB zone.

#### **7. Graphical Rendering ( UpdateOBGraphics )**

* Manages rectangle objects ( OBJ\_RECTANGLE ) and text labels dynamically.
* Respects the maximum limit set by InpMaxOB , automatically cleaning up expired or mitigated visual zones to keep the chart clutter-free.
