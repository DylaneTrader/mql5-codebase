# Traders_Dynamic_Index

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:00Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22777
- **Fichiers** : `Traders_Dynamic_Index.mq5`

> Indicator Traders Dynamic Index

## Description

Traders Dynamic Index oscillator defines and displays trend direction, as well as market power and volatility.

The indicator features eleven customizable parameters:

* **RSI period** - RSI calculation period
* **RSI applied price**
* **Volatility band period**
* **RSI smoothing period**
* **RSI smoothing method**
* **Signal smoothing period**
* **Signal smoothing method**
* **Overbought** - overbought level
* **Oversold** - oversold level
* **Show Market Base line** (Yes/No)
* **Show Volatility band lines** (Yes/No)

**Interpretation**:

*In general case:*   
when the green RSI line goes over the red one, it means the market is bullish. when the green RSI line is below the red one, it means the market is bearish.

![](https://c.mql5.com/18/289/Traders_Dynamic_Index_rg__1.png)

*Base market line:*   
It is recommended to trade when the line is in the range from the overbought to the oversold level. When the market base line approaches the range borders, expect a trend direction change.

![](https://c.mql5.com/18/289/Traders_Dynamic_Index_mb__1.png)

*Volatility bands:*   
when the market is fast and active, the bands expand - trade in the direction of RSI and signal lines. During quiet periods, consolidations, waiting for news, etc., the bands are narrowed. If the bands are in a narrow range for a long time, expect a strong price spike and start of movement.

![](https://c.mql5.com/18/289/Traders_Dynamic_Index_vb__1.png)
