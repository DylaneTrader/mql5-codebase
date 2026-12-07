# ZIGZAG CALIBRATION TOOLS

- **Catégorie** : Indicators
- **Auteur** : [Salah Hachani](https://www.mql5.com/en/users/parisparis)
- **Publié** : 2025-09-13T12:49Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/62603
- **Fichiers** : `calibration_indicator_with_zigzag.mq5`

> Allows you to easily visualize bullish and bearish periods confirmed by the zigzag indicator using vlines. You can control the display of the zigzag, choosing to start from the beginning of the chart or from a certain number of bars, as well as the display of labels showing the price of the peak or trough, the direction of the past period, and its amplitude in pips. Of course, it works on the main window as well as on sub-windows. WARNING!!! This is a valuable aid to understanding and calibrating indicators and developing strategies, but it is not intended for direct use. Translated with DeepL.com (free version)

## Description

### 

### Purpose

This is not just a regular ZigZag.  
 It has been designed as a**precise visual reference tool** to  help**balance** or **analyze** other  indicators, whether on the main chart or in sub-windows.

It works**only with confirmed ZigZag values**, ensuring that the displayed points are fully reliable.  
 Each detected move is enriched with key information:

* The**periods** defined  by the ZigZag
* The**exact price** of  the top or bottom
* The**direction** and **movement**
* The**number of pips** covered

All this is displayed in a clear way and can be**fully disabled** via  simple checkboxes in the settings.

---

### Main Features

1. **Custom ZigZag**

   * Adjustable colour, thickness, and style
   * Option to turn ZigZag display on/off
2. **Visual Markers**

   * Colored vertical lines for each top and bottom
   * Distinct colours for highs and lows
   * Perfect alignment with the corresponding bars
3. **Dynamic Labels**

   * Price display + direction symbol (triangle ▲ or ▼)
   * Number of pips between two ZigZag points
   * Adjustable font size and color
   * Smart positioning to avoid overlapping with price candles
4. **Full Control**

   * Boolean parameters to toggle ZigZag and labels independently
   * Option to limit the number of analyzed bars for better performance
   * Automatic removal of all indicator objects upon uninstall
