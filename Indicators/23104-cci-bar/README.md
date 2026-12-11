# CCI_Bar

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-11-20T12:45Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23104
- **Fichiers** : `CCI_Bar.mq5`

> CCI Bar indicator

## Description

CCI Bar signal indicator. The indicator displays the colored diagram of CCI indicator status relative to its oversold/overbought levels (above/below/upward crossing/downward crossing).

There are five inputs:

* **CCI period** - CCI calculation period
* **Overbought** - overbought level
* **Oversold** - oversold level
* **Buy entry level**
* **Sell entry level**

* In case CCI value is within Overbought/Oversold levels

+ If CCI values are increasing, blue signal pointers are set
+ If CCI are falling, orange signal pointers are set

* If CCI value is beyond Overbought/Oversold levels, the gray signal pointers are set

* If Buy entry level is crossed upwards, the green signal pointer is placed
* If Sell entry level is crossed downwards, the red signal pointer is placed

![](https://c.mql5.com/18/290/CCI_Bar2__1.png)

![](https://c.mql5.com/18/290/CCI_Bar3__1.png)

![](https://c.mql5.com/18/290/CCI_Bar_cci__1.png)
