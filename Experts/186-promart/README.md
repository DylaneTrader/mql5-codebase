# ProMart

- **Catégorie** : Experts
- **Auteur** : [Grigoriy Chaunin](https://www.mql5.com/en/users/foxrex)
- **Publié** : 2010-09-21T11:20Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/186
- **Fichiers** : `martingail.mqh`, `ontesterfunctions.mqh`, `promart.mq5`

> The Improved version of MаrtGreg Expert Advisor.

## Description

An Expert Advisor opens position using two [MACD](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/macd "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/macd") indicators. It reverts the position in the case of loss. It uses a martingale with the limited number of doublings. The doublings can be disabled.

**Input parameters:**

* DML- amount of money, used for 1 lot;
* Ud - number of doublings. It starts from 0 - no doublings;
* Stop - stop loss in points;
* Tp - take profit in points;
* Slipage - slippage in points;
* MACD1Fast - Fast [ЕМА](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma") of MACD, used for the entry;
* MACD1Slow - Slow ЕМА;
* MACD2Fast - Fast ЕМА of MACD, used to determine the trend;
* MACD2Slow - Slow ЕМА.

**Testing results:**  

![ProMart](https://c.mql5.com/18/255/ProMart_Test_Results__2.png "ProMart")
