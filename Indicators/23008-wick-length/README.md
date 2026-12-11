# Wick_Length

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-11-20T12:49Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23008
- **Fichiers** : `Wick_Length.mq5`

> Wick length indicator

## Description

Wick length indicator displays the candle wick length in points in a separate chart window.

It has one configurable parameter:

* **Method** - display method

+ **Separated** - separate
+ **Separated Opposite Only** - separated, opposite wicks only
+ **Cumulative**
+ **Difference**

---

Display methods:

1. **Separated display method:**  
   Wick length is displayed "as is":   
   Upper wick - upper wick length,  
   Lower wick - lower wick length
2. **Separated, opposite wicks only:**  
   * **If the candle is bullish:**  
     Upper wick = 0  
     Lower wick = lower wick length
   * **If the candle is bearish:**  
     Upper wick = upper wick length  
     Lower wick = 0
3. **Cumulative:**  
   The 'Upper wick' buffer is named "Wick cumulative" and displays the sum of the upper and lower candle wick  
   The 'Lower wick' buffer is not displayed
4. **Difference:**  
   The 'Upper wick' buffer is named "Wick difference" and displays the difference between the candle's upper and lower candle  
   The 'Lower wick' buffer is not displayed

---

![](https://c.mql5.com/18/289/Wick_Length_sep__1.png)

Fig. 1. Wick length, Method = Separated

![](https://c.mql5.com/18/289/Wick_Length_sep_opp__1.png)

Fig. 2. Wick length, Method = Separated Opposite Only

![](https://c.mql5.com/18/289/Wick_Length_cmlt__1.png)

Fig. 3. Wick length, Method = Cumulative

![](https://c.mql5.com/18/289/Wick_Length_diff__1.png)

Fig. 4. Wick length, Method = Difference
