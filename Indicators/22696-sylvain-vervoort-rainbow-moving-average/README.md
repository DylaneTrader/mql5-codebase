# Sylvain_Vervoort_rainbow_moving_average

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22696
- **Fichiers** : `Sylvain_Vervoort_rainbow_moving_average.mq5`

> Indicator Sylvain Vervoort rainbow moving average

## Description

Sylvain Vervoort Rainbow Moving Average

It has one adjustable parameter:

* **Period** - calculation period

Calculations:

SVRMA = Value / 20.0

where:

Value = 5.0 \* MA1 + 4.0 \* MA2 + 3.0 \* MA3 + 2.0 \* MA4 + MA5 + MA6 + MA7 + MA8 + MA9 + MA10

MA1 = SMA(Close,Period)  
MA2 = LWMA(MA1, Period)  
MA3 = LWMA(MA2, Period)  
MA4 = LWMA(MA3, Period)  
MA5 = LWMA(MA4, Period)  
MA6 = LWMA(MA5, Period)  
MA7 = LWMA(MA6, Period)  
MA8 = LWMA(MA7, Period)  
MA9 = LWMA(MA8, Period)  
MA10= LWMA(MA9, Period)

![](https://c.mql5.com/18/289/Sylvain_Vervoort_rainbow_moving_average__1.png)
