# APTR

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:17Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22494
- **Fichiers** : `APTR.mq5`

> Average Percentage True Range indicator

## Description

Average Percentage True Range indicator was described in Stock&Commodities (November 2015).

It has one configurable parameter:

* **Period** - calculation period

Calculation:

APTR = 100.0 \* SMA(PTR, Period)

where:

PTR = Max(s1,s2,s3)  
s1 = 2.0 \* (High-Low) / (High+Low)  
s2 = 2.0 \* (High-PrevClose) / (High+PrevClose)  
s3 = 2.0 \* (Low-PrevClose) / (3.0\*Low-Prevlose)

![](https://c.mql5.com/18/288/APTR__1.png)
