# MACD_Overlay

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T08:48Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23427
- **Fichiers** : `MACD_Overlay.mq5`

> Indicator MACD Overlay

## Description

Indicator MACD Overlay displays the chart as colored candles according to the data from oscillator MACD.

It has five adjustable parameters:

* **Data MACD Compare mode** - MACD data comparison mode

+ **MACD and signal Lines** - MACD line and signal line
+ **MACD vs zero line** - MACD line referred to zero
+ **Current and previous MACD values** - comparing the current and previous values of the MACD line

* **MACD fast EMA period** - MACD indicator's fast EMA calculation period
* **MACD slow EMA period** - MACD indicator's slow EMA calculation period
* **MACD period signal line** - MACD indicator's signal line calculation period
* **MACD applied price** - MACD indicator's calculation price

**MACD and signal Lines:**

* If the MACD line is above the signal line,  
  then the bullish candle is displayed in green  
  the bearish candle is displayed in light-green

* If the MACD line is below the signal line,  
  then the bearish candle is displayed in red  
  the bullish candle is displayed in light-red

**MACD vs zero line:**

* If the MACD line is above zero,  
  then the bullish candle is displayed in green  
  the bearish candle is displayed in light-green

* If the MACD line is below zero,  
  then the bearish candle is displayed in red  
  the bullish candle is displayed in light-red

**Current and previous MACD values:**

* If the MACD line values grow,  
  then the bullish candle is displayed in green  
  the bearish candle is displayed in light-green

* If the MACD line values fall,  
  then the bearish candle is displayed in red  
  the bullish candle is displayed in light-red

![](https://c.mql5.com/18/290/MACD_Overlay0__1.png)

Fig. 1. MACD Overlay + MACD. Data MACD Compare mode = MACD and signal Lines

![](https://c.mql5.com/18/290/MACD_Overlay1__1.png)

Fig. 2. MACD Overlay + MACD. Data MACD Compare mode = MACD vs zero line

![](https://c.mql5.com/18/290/MACD_Overlay2__1.png)

Fig. 3. MACD Overlay + MACD. Data MACD Compare mode = Current and previous MACD values
