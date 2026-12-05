# Dual Trix Expert Advisor

- **Catégorie** : Experts
- **Auteur** : [Grigoriy Chaunin](https://www.mql5.com/en/users/foxrex)
- **Publié** : 2010-08-12T10:12Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/165
- **Fichiers** : `martingail.mqh`, `ontesterfunctions.mqh`, `tootrix.mq5`

> It uses martingale, the number of doublings is limited.

## Description

The Expert Advisor is based on Dual [Trix](/en/code/76) indicators. It uses martingale, the number of doublings is limited.

It has good backtesting results for last year (EURUSD, M5).

![Dual Trix Expert Advisor](https://c.mql5.com/18/255/Trix2__4.png "Dual Trix Expert Advisor")

Copy the library files (.mqh) to: terminal\_data\_folder\MQL5\Include\

**Input parameters:**

* DML - Lot size (in deposit money);
* UD - number of doublings;
* Stop - Stop Loss in points;
* Tp - Take Profit in points;
* Slipage - Slippage in points;
* Fast - Fast Trix period;
* Slow - Slow Trix period.
