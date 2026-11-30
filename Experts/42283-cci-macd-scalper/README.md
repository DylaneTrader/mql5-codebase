# CCI + MACD Scalper

- **Catégorie** : Experts
- **Auteur** : [Dorde Milovancevic](https://www.mql5.com/en/users/djjosik)
- **Publié** : 2023-01-16T01:49Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/42283
- **Fichiers** : `CCI_MACD_Scalper.mq5`

> Strategy that uses the CCI indicator 0-line cross to spot trades and the MACD indicator to confirm them.

## Description

Strategy tested on EURUSD pair, works best on M15 period.

Indicators used:

- EMA (default period 34)

- CCI (default MA period 50)

- MACD (default MT5 settings)

The strategy goes as follows:

For BUY orders:

- The candle must close ABOVE the EMA

- The CCI indicator must cross the 0 level and go into the positive

- The MACD indicator must be below 0 and make a cross while below the 0 level

For SELL orders:

- The candle must close above the EMA

- The CCI indicator must cross the 0 level and go into the positive

- The MACD indicator must be below 0 and make a cross while below the 0 level
