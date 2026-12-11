# DNC_Percentage

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-10-25T18:34Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22193
- **Fichiers** : `DNC_Percentage.mq5`

> DNC Percentage indicator

## Description

DNC Percentage oscillator displays a relative price position inside the [Donchian channel](/en/code/22191) in a separate window.

It has two configurable parameters:

* **Period** - calculation period
* **Analyze current bar** - consider the value of the current bar in calculations (Yes/No)

Calculation:

```
Percentage = ((Close - Bottom) / (Top - Bottom)) * 100.0
```

where:

```
Top    = Max(High, Period)
Bottom = Min(Low, Period)
```

![](https://c.mql5.com/18/287/DNC_Percentage__1.png)

Fig. 1. DNC Percentage

![](https://c.mql5.com/18/287/DNC_Percentage_dnc__1.png)

Fig. 2. DNC Percentage  and Donchian channel
