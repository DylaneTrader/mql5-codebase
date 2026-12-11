# Aroon_Filter

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-10-25T18:35Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22183
- **Fichiers** : `Aroon_Filter.mq5`

> Aroon Filter indicator

## Description

Aroon Filter oscillator is based on [Aroon](/en/code/21022) indicator and is a modified [Aroon Horn](/en/code/22182) oscillator - the ratio to the calculation period has been removed.   
The indicator displays a trend direction filtering minor fluctuations.

It features two adjustable parameters

* **Period** - Aroon calculation period
* **Filter** - filter size

Calculation:

```
AF = Up - Dn
```

where:

```
Up = 100.0 * (Period-MaxBar+index) / Period
Dn = 100.0 * (Period-MinBar+index) / Period
MaxBar, MinBar - High and Low prices index in the Period range
index - current bar index
```

A bullish trend is displayed in **green**   
A bearish trend is displayed in **red**  
Sorted out values are displayed in **gray**

![](https://c.mql5.com/18/287/Aroon_Filter__1.png)
