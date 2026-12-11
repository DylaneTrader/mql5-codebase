# OBOS

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-10-25T18:35Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22186
- **Fichiers** : `OBOS.mq5`

> OBOS indicator

## Description

Overbought/Oversold oscillator displays the market movement direction color histogram in a separate window.

The indicator has three input parameters:

* **Period** - calculation period
* **Overbought** - overbought level
* **Oversold** - oversold level

Calculation:

```
Up = EMA(EMA((WP-EMA(WP)) / StdDev(WP)))
Down = EMA(Up, Period)
```

where:

```
EMA - EMA(PRICE_WEIGHTED, Period)
StdDev - StdDev(PRICE_WEIGHTED, Period)
WP - weighted price (High+Low+Close+Close)/4
```

The upward movement is displayed by the **green** histogram  
The downward movement is displayed by the **red** histogram  
Uncertain movement is displayed by the **gray** histogram

![](https://c.mql5.com/18/287/OBOS__1.png)
