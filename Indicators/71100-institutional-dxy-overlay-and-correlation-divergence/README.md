# Institutional DXY Overlay and Correlation Divergence

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-03-27T17:06Z
- **Mis à jour** : 2026-09-11T10:07Z
- **Source** : https://www.mql5.com/en/code/71100
- **Fichiers** : `Institutional_DXY_Overlay.mq5`

> A professional intermarket analysis tool. It overlays the USD Index (DXY) on any chart to identify SMT Divergences and institutional correlation shifts in real-time.

## Description

In quantitative and institutional trading, no asset moves in a vacuum. The US Dollar Index (DXY) is the primary driver of global liquidity. Professional traders use Intermarket Analysis to spot "SMT Divergences" — situations where the correlation between the DXY and its counterparts (like EURUSD, GBPUSD, or Gold) breaks down, signaling an imminent institutional reversal.

The Institutional DXY Overlay is a high-performance utility that synchronizes and plots the Dollar Index directly on your trading chart. This allows for immediate visual confirmation of Smart Money footprints without switching windows.

[![Print](https://c.mql5.com/18/178/Print__19.jpg "Print")](https://c.mql5.com/18/178/Print__18.jpg "https://c.mql5.com/18/178/Print__18.jpg")

### 

### **Key Technical Features**

* **Multi-Symbol Synchronization:** Uses advanced iClose requests to pull data from a secondary symbol (default: DXY or USDX) and aligns it perfectly with the primary chart's timeframes.
* **Dynamic Scaling:** Automatically adjusts the overlay scale to fit your current price action, ensuring the correlation is visually intuitive regardless of price magnitude differences.
* **SMT Divergence Spotter:** Essential for identifying when the DXY makes a Higher High while the correlated pair fails to make a Lower Low (a classic sign of institutional accumulation).
* **Optimized Engine:** Built with efficient data polling to ensure zero impact on terminal latency, even when scanning deep historical data.

### 

### **Input Parameters**

* **OverlaySymbol:** The symbol to overlay (Default: "DXY" or "USDX").
* **LineColor / LineWidth:** Fully customizable visual appearance.
* **InvertCorrelation:** Toggle to mirror the symbol (useful for EURUSD vs DXY).
