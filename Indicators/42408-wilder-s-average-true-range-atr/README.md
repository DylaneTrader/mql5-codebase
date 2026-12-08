# Wilder's Average True Range (ATR)

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2023-01-22T13:25Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/42408
- **Fichiers** : `Wilderrs_Average_True_Range.mq5`

> An implementation of the original Average True Range indicator by John Welles Wilder Jr. as described in his bookNew Concepts in Technical Trading Systems [1978].

## Description

This indicator implements the original “**Average True Range (ATR)**” developed by *John Welles Wilder Jr.*, as described in his book—*New Concepts in Technical Trading Systems [1978]*.

It uses *Wilder’s moving average*, also known as the *smoothed moving average (SMMA)*, instead of a *simple moving average (SMA)* as used on *MetaTrader’s* built-in ATR indicator. The default period applied is 7, instead of 14, as per the description in his book.

The code uses conditional compilation and will compile on both MQL4 and MQL5. Please note that all my *CodeBase* publications’ source code are now also available in “Public Projects” tab of *MetaEditor* under the name “FMIC”.

> ![](https://c.mql5.com/18/296/MT5chart__1.png) ![](https://c.mql5.com/18/296/MT5properties__1.png)
