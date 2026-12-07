# Average Range

- **Catégorie** : Indicators
- **Auteur** : [Mahmut Deniz](https://www.mql5.com/en/users/mahmutdeniz)
- **Publié** : 2025-08-17T12:36Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/54247
- **Fichiers** : `AverageRange.mq5`

> It is an indicator that determines target levels according to the average of price movements.

## Description

It is an indicator that determines target levels according to the average of price movements on an annual, monthly, weekly or 4-hourly basis.

The current levels are determined as follows;

OpenBuffer[i] = PeriodOpenPrice;

HighBuffer[i] = PeriodOpenPrice + adr/2;

LowBuffer[i] = PeriodOpenPrice - adr/2;

MaxHighBuffer[i] = PeriodOpenPrice + adr;

MinLowBuffer[i] = PeriodOpenPrice - adr;

![](https://c.mql5.com/18/166/AVR_ScreenSoot.png)
