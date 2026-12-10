# Stochastics_Overlay

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T08:49Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23430
- **Fichiers** : `Stochastics_Overlay.mq5`

> Indicator Stochastic Overlay

## Description

Indicator Stochastic Overlay displays the chart as colored candles in accordance with the data of oscillator Stochastic.

It has eight adjustable parameters:

* **Data Stochastic Compare mode** - Stochastic data comparison mode

+ **Stochastic's main and signal lines** - Stochastic main line and signal line
+ **Stochastic vs level 50** - Stochastic line as referred to level 50
+ **Current and previous stochastic values** - comparing the current and previous values of the Stochastic line
+ **Stochastic vs OB/OS levels** - Stochastic line as referred to the overbought/oversold levels

* **Stochastic %K period** - Stochastic %K line calculation period
* **Stochastic %D period** - Stochastic %D line calculation period
* **Stochastic slowing** - Stochastic slowing calculation period
* **Stochastic price field** - Stochastic calculation prices
* **Stochastic method** - Stochastic calculation method
* **Stochastic overbought** - Stochastic overbought level
* **Stochastic oversold** -  Stochastic oversold level

******Stochastic's main and signal lines****:**

* If the main line of Stochastic is above the signal line,   
  then the bullish candle is displayed in green  
  the bearish candle is displayed in light-green

* If the main line of Stochastic is below the signal line,  
  then the bearish candle is displayed in red  
  the bullish candle is displayed in light-red

* In all other cases, the candle is gray

****Stochastic vs level 50**:**

* If the line of Stochastic is above level 50,  
  then the bullish candle is displayed in green  
  the bearish candle is displayed in light-green

* If the line of Stochastic is below level 50,  
  then the bearish candle is displayed in red  
  the bullish candle is displayed in light-red

* In all other cases, the candle is gray

**Current and previous stochastic values:**

* If the main line values of Stochastic grow,  
  then the bullish candle is displayed in green  
  the bearish candle is displayed in light-green

* If the main line values of Stochastic fall,  
  then the bearish candle is displayed in red  
  the bullish candle is displayed in light-red

* In all other cases, the candle is gray

****Stochastic  vs OB/OS levels**:**

* If the main line of Stochastic is above the overbought level,  
  then the bullish candle is displayed in green  
  the bearish candle is displayed in light-green

* If the main line of Stochastic is below the oversold level,  
  then the bearish candle is displayed in red  
  the bullish candle is displayed in light-red

* In all other cases, the candle is gray

![](https://c.mql5.com/18/290/Stochastics_Overlay0__1.png)

Fig. 1. Stochastic Overlay + Stochastic. Data Stochastic Compare mode = Stochastic's main and signal lines

![](https://c.mql5.com/18/290/Stochastics_Overlay1__1.png)

Fig. 2. Stochastic Overlay + Stochastic. Data Stochastic Compare mode = Stochastic vs level 50

![](https://c.mql5.com/18/290/Stochastics_Overlay2__1.png)

Fig. 3. Stochastic Overlay + Stochastic. Data Stochastic Compare mode = Current and previous stochastic values

![](https://c.mql5.com/18/290/Stochastics_Overlay3__1.png)

Fig. 4. Stochastic Overlay + Stochastic. Data Stochastic Compare mode = Stochastic vs OB/OS levels
