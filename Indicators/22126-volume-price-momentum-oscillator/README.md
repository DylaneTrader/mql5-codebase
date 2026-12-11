# Volume_Price_Momentum_Oscillator

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-10-25T18:39Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22126
- **Fichiers** : `Volume_Price_Momentum_Oscillator.mq5`

> Volume Price Momentum Oscillator

## Description

Volume Price Momentum oscillator is a volume and price momentum.

It has one configurable parameter:

* **Period** - calculation period

Calculation:

```
VPMO = EMA(VPM, Period)
```

where:

```
VPM = Volume * (Close - PrevClose)
```

![](https://c.mql5.com/18/287/Volume_Price_Momentum_Oscillator__1.png)
