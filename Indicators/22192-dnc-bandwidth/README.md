# DNC_Bandwidth

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-10-25T18:34Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22192
- **Fichiers** : `DNC_Bandwidth.mq5`

> DNC Band Width indicator

## Description

DNC Band Width oscillator displays the [Donchian channel](/en/code/22191) width in a separate window.

The indicator has three input parameters:

* **Period** - calculation period
* **Analyze current bar** - consider the value of the current bar in calculations (Yes/No)
* **Data in points** - display the indicator data in points (Yes/No)

Calculation:

```
Width = Top - Bottom
```

where:

```
Top    = Max(High, Period)
Bottom = Min(Low, Period)
```

![](https://c.mql5.com/18/287/DNC_Bandwidth__1.png)

Fig. 1. DNC Band Width

![](https://c.mql5.com/18/287/DNC_Bandwidth_dnc__1.png)

Fig. 2. DNC Band Width and Donchian channel
