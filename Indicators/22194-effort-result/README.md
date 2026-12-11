# Effort_Result

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-10-25T18:33Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22194
- **Fichiers** : `Effort_Result.mq5`

> Effort Result indicator

## Description

Effort Result oscillator displays correlation of the price change speed to the maximum volume for the specified time interval.

It has one configurable parameter:

* **Period** - calculation period

Calculation:

```
ER = ROC / MaxVol
```

where:

```
ROC = 100.0 * (Price / Price[Period]-1)
Price = SMA(Close, Period)
MaxVol - maximum volume in the Period range
```

*The indicator has a peculiarity: sharp spikes of the oscillator values often forecast a price reversal towards the oscillator reversal*

![](https://c.mql5.com/18/287/Effort_Result__1.png)
