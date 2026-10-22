# EMA Cross Scalper M15 (XAUUSD, WIB session filter)

- **Catégorie** : Experts
- **Auteur** : [Cintia Andrea Boos](https://www.mql5.com/en/users/boosandr)
- **Publié** : 2026-10-10T12:05Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/77180
- **Fichiers** : `EMA_Cross_Scalper_M15.mq5`

> EMA(10) x EMA(30) scalper for XAUUSD on the M15 timeframe with a Jakarta session filter. Educational example: fixed lot size, SL/TP in points, maximum of 1 position, spread filter. Tested on 100% real ticks.

## Description

![XAUUSD M15 backtest, 100% real ticks, 22 trades — balance curve per closed trade](https://c.mql5.com/18/184/EMA_Cross_Scalper_M15_Backtest.png "XAUUSD M15 backtest, 100% real ticks, 22 trades — balance curve per closed trade")

| Input | Default | Meaning |
| --- | --- | --- |
| InpFastEMA, InpSlowEMA | 10, 30 | EMA periods, M15 closed bars |
| InpSignalTF | M15 | Signal timeframe |
| InpStartHourWIB, InpEndHourWIB | 19, 22 | WIB session hours |
| InpLot | 0.01 | Fixed lot |
| InpSLpoints, InpTPpoints | 70, 200 | SL/TP in points |
| InpMaxPos | 1 | Maximum positions |
| MaxInpSpreadPoints | 100 | Spread filter (0 = off) |
| InpMagic, InpDeviation | 20260909, 10 | Magic, slippage |
