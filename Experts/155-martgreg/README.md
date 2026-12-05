# MartGreg

- **Catégorie** : Experts
- **Auteur** : [Grigoriy Chaunin](https://www.mql5.com/en/users/foxrex)
- **Publié** : 2010-08-05T10:56Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/155
- **Fichiers** : `martgreg_1.mq5`, `martingail.mqh`, `ontesterfunctions.mqh`

> An Expert Advisor, based on two MACD, it uses the martingale money management system.

## Description

The Expert Advisor uses two [MACD](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/macd "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/macd") indicators. The first MACD is used to find the deal entry, the second is used to determine the trend.

The money management is based on the fixed part and martingale system with limited number of doubles.

The libraries must be placed to the terminal\_data\_folder\MQL5\Include folder of the client terminal.

**Input parameters:**

* DML- deposit size for minimal allowed lot for the account;
* Ud - number of doublings. It begans with 0 - no doublings;
* Stop - Stop Loss value in points;
* Tp - Take Profit value in points;
* Slipage - Slippage in points;
* MACD1Fast - Fast ЕМА for MACD, used to find the entry;
* MACD1Slow - Slow ЕМА;
* MACD2Fast - Fast ЕМА for MACD, used to determine the trend;
* MACD2Slow - Slow ЕМА.
