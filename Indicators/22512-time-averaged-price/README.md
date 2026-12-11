# Time_Averaged_Price

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:15Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22512
- **Fichiers** : `Time_Averaged_Price.mq5`

> Time Averaged Price indicator

## Description

Time Averaged Price draws the line with its values calculated by prices in a specified range.

It has two configurable parameters:

* **Period** - calculation period
* **Applied price**

The calculation depends on the selected calculation price:

* Close price: TAP = Close[Period-1]

* Open price: TAP = Open[Period-1]

* High price: TAP = Max

* Low price: TAP = Min

* Median price: TAP = (Max+Min)/2.0

* Typical price: TAP = (Max+Min+Close)/3.0

* Weighted price: TAP = (Max+Min+2.0\*Close)/4.0

where:

Min, Max - Low and High prices in the Period range

![](https://c.mql5.com/18/288/Time_Averaged_Price__1.png)

Fig. 1. Time Averaged Price, Close

![](https://c.mql5.com/18/288/Time_Averaged_Price_h__1.png)

Fig. 2. Time Averaged Price, High

![](https://c.mql5.com/18/288/Time_Averaged_Price_l__1.png)

Fig. 3. Time Averaged Price, Low

![](https://c.mql5.com/18/288/Time_Averaged_Price_m__1.png)

Fig. 4. Time Averaged Price, Median

![](https://c.mql5.com/18/288/Time_Averaged_Price_w__1.png)

Fig. 5. Time Averaged Price, Weighted
