# Watermark

- **Catégorie** : Indicators
- **Auteur** : [Gustavo Franthesco Kerntopf](https://www.mql5.com/en/users/virologustavo)
- **Publié** : 2025-06-30T12:09Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/59930
- **Fichiers** : `Watermark.mq5`

> The Watermark indicator is lightweight and efficient, designed to display an informative watermark over the main MetaTrader 5 chart. It automatically shows the current symbol, chart time and asset description, allowing traders to customise their interface with style and convenience.

## Description

### **Key Features**

---

### 1. **dynamic watermarking**

* Automatically displays the **current symbol**  (e.g. EURUSD) and the **active timeframe**  (e.g. M15).
* Shows the **description of the asset**  (such as "EURUSD - Euro vs US Dollar" or "XAUUSD - Gold").
* Fully visible on the chart without hindering visual analysis.

### --- 2. **responsive design**

* Adjusts the font size in proportion to the screen resolution.
* Repositions centred elements even after the chart has been resized.
* Works in any MetaTrader 5 window size.

### --- 3 **Simple customisation**

* **Watermark colour** : Set with RGBA to adjust transparency and tone.
* **Font size** : Configurable via input parameter ( InputFontSize ).

### --- 4 **. lightweight and efficient**

* Does not use buffers or technical plots.
* Consumes few MT5 terminal resources.
* Clean and modular code, easy to integrate or adapt.

### --- 5. **full compatibility**

* Currency pairs
* Indices
* Commodities (such as gold and silver)
* Futures contracts
* Stocks

### ---

![](https://c.mql5.com/18/163/Watermark.png)
