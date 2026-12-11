# Time_Averaged_MA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:15Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22514
- **Fichiers** : `Time_Averaged_MA.mq5`

> Time Averaged MA indicator

## Description

Time Averaged Moving Average is a moving average based on [Time Averaged Price indicator](/en/code/22512). It draws a smoothed line with its values calculated by prices in a specified range.

It has four inputs:

* **Period** - calculation period
* **Applied price**
* **Smoothing period**
* **Smoothing method**

Calculation:

TAMA = MA(TAP, Smoothing period, Smoothing method)

where:

TAP calculation depends on the selected calculation price (Applied price):

* Close price: TAP = Close[Period-1]

* Open price: TAP = Open[Period-1]

* High price: TAP = Max

* Low price: TAP = Min

* Median price: TAP = (Max+Min)/2.0

* Typical price: TAP = (Max+Min+Close)/3.0

* Weighted price: TAP = (Max+Min+2.0\*Close)/4.0

Min, Max - Low and High prices in the Period range

[Time Averaged Price](/en/code/22512) is not required for calculation.

![](https://c.mql5.com/18/288/Time_Averaged_MA__1.png)

Fig. 1. Time Averaged MA, Close

![](https://c.mql5.com/18/288/Time_Averaged_MA_h__1.png)

Fig. 2. Time Averaged MA, High

![](https://c.mql5.com/18/288/Time_Averaged_MA_l__1.png)

Fig. 3. Time Averaged MA, Low

![](https://c.mql5.com/18/288/Time_Averaged_MA_m__1.png)

Fig. 4. Time Averaged MA, Median

![](https://c.mql5.com/18/288/Time_Averaged_MA_w__1.png)

Fig. 5. Time Averaged MA, Weighted
