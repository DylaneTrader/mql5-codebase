# TrendCapture

- **Catégorie** : Experts
- **Auteur** : [Dmitry Fedoseev](https://www.mql5.com/en/users/integer)
- **Publié** : 2012-11-19T16:00Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1075
- **Fichiers** : `trendcapture.mq5`

> The Expert Advisor operating based on the SAR and ADX indicators where the permitted trade direction is selected based on trade results.

## Description

This Expert Advisor is rewritten from MQL4 and was originally published here [https://www.mql5.com/en/code/8146](https://www.mql5.com/en/code/8146 "https://www.mql5.com/en/code/8146") by its author [Reshetov](https://www.mql5.com/en/users/reshetov "https://www.mql5.com/en/users/reshetov").

**How It Works**

The direction for an entry is determined by the [SAR](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/psar "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/psar") indicator, provided that [ADX](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/admi "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/admi") is lower than the level specified. If the last trade was winning, a position can be opened in the direction of the last winning trade. If the last trade was losing, a position can be opened only in the direction opposite to that of the last trade.  
  
The image shows the performance of the Expert Advisor in the strategy tester's visual mode.

![](https://c.mql5.com/18/186/1__3.png)

**Parameters**

* Lots - Lot.
* MaximumRisk - Risk (it is used if Lots=0).
* StopLoss - Stop Loss in points.
* TakeProfit - Take Profit in points.
* SARStep - SAR step.
* SARMax - maximum SAR step.
* ADXPeriod - ADX period.
* ADXLevel - ADX level.
* Shift - The bar on which the indicator values are checked.
* BreakEven - Profit level of a position expressed in points in order to move the Stop Loss to the breakeven level. If the value is 0, the function is disabled.
