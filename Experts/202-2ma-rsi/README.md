# 2MA_RSI

- **Catégorie** : Experts
- **Auteur** : [Grigoriy Chaunin](https://www.mql5.com/en/users/foxrex)
- **Publié** : 2010-10-15T11:02Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/202
- **Fichiers** : `2ma_rsi.mq5`, `martingail.mqh`, `ontesterfunctions.mqh`

> This Expert Advisor uses two Moving Averages and RSI indicator.

## Description

This Expert Advisor uses two [Moving Averages](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma") and [RSI](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/rsi "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/rsi") indicator.

It has two money management systems - fixed lot and martingale. The martingale can be disabled.

**Input parameters:**

* PeriodFast - fast MA period;
* PeriodSlow - slow MA period;
* ShiftFast - fast MA shift;
* ShiftSlow - slow MA shift;
* RSI - RSI period;
* Perekup - overbought RSI level;
* Pereprod - oversold RSI level;
* Stop - Stop Loss in points;
* Tp - Take Profit in points;
* DML - margin for 1 lot;
* UD - number of doublings;
* Slipage - slippage in points.
