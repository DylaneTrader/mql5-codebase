# GHLA_ST_Bar

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:08Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22623
- **Fichiers** : `GHLA_ST_Bar.mq5`

> Gann HiLo Activator/SuperTrend Bar indicator

## Description

Gann HiLo Activator/SuperTrend Bar signal indicator is based on [Gann HiLo Activator](/en/code/22621) and [SuperTrend](/en/code/22611) indicators.

It has four inputs:

* **GHLA period** - Gunn HiLo Activator calculation period
* **SuperTrend period** - SuperTrend calculation period
* **SuperTrend shift** - SuperTrend line shift relative to the price
* **Use SuperTrend filter** - use the trend filter in SuperTrend (Yes/No)

Gunn HiLo Activator and SuperTrend are not required. They are calculated by the indicator independently.

If both Gunn HiLo Activator and SuperTrend indicators show an uptrend, the green label is set  
If both indicators show a downtrend, the red label is set  
 In any other cases, the gray label is placed.

![](https://c.mql5.com/18/194/GHLA_ST_Bar_2__1.png)

![](https://c.mql5.com/18/194/GHLA_ST_Bar_3__1.png)

![](https://c.mql5.com/18/194/GHLA_ST_Bar_4__1.png)
