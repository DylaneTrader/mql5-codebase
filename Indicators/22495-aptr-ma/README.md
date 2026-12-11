# APTR_MA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:17Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22495
- **Fichiers** : `APTR_MA.mq5`

> Average Percentage True Range indicator with MA adjustments

## Description

Average Percentage True Range indicator with MA adjustments is an extended version of the [Average Percentage True Range](/en/code/22494) indicator described in Stock&Commodities (November 2015).

It has two configurable parameters:

* **Period** - calculation period
* **MA method** - МА calculation method

Calculation:

APTR = 100.0 \* MA(PTR, Period, MA method)

where:

PTR = Max(s1,s2,s3)  
s1 = 2.0 \* (High-Low) / (High+Low)  
s2 = 2.0 \* (High-PrevClose) / (High+PrevClose)  
s3 = 2.0 \* (Low-PrevClose) / (3.0\*Low-Prevlose)

*When selecting the Simple calculation mode, the indicator is completely identical to the [Average Percentage True Range](/en/code/22494) indicator*

![](https://c.mql5.com/18/288/APTR_MA_sma__1.png)

Fig. 1. Average Percentage True Range, Method = Simple

![](https://c.mql5.com/18/288/APTR_MA_ema__1.png)

Fig. 2. Average Percentage True Range, Method = Exponential

![](https://c.mql5.com/18/288/APTR_MA_smma__1.png)

Fig. 3. Average Percentage True Range, Method = Smoothed

![](https://c.mql5.com/18/288/APTR_MA_lwma__1.png)

Fig. 4. Average Percentage True Range, Method = Linear weighted
