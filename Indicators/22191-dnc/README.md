# DNC

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-10-25T18:35Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22191
- **Fichiers** : `DNC.mq5`

> DNC indicator

## Description

DNC indicator - Donchian channel.

The indicator has three input parameters:

* **Period** - calculation period
* **Analyze current bar** - consider the value of the current bar in calculations (Yes/No)
* **Show middle line** - display the channel middle line (Yes/No)

Calculation:

```
Top    = Max(High, Period)
Bottom = Min(Low, Period)
Middle = (Top + Bottom) / 2
```

![](https://c.mql5.com/18/287/DNC__1.png)
