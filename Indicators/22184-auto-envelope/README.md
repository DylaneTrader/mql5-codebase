# Auto_Envelope

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-10-25T18:35Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22184
- **Fichiers** : `Auto_Envelope.mq5`

> Auto Envelope indicator

## Description

Auto Envelope is an envelope indicator that automatically changes the channel size calculating the standard deviation for the last 100 bars. It is designed to change the value no more than once a week, which makes it suitable even for intraday data.

It has four inputs:

* **MA period** - moving average calculation period
* **MA method** - moving average calculation method
* **Deviation factor** - standard deviation ratio
* **Deviation period** - standard deviation calculation period

Calculation:

```
Central = MA
Top = Central + Channel / 2.0
Bottom = Central - Channel / 2.0
```

where:

```
Channel = StdDev * Deviation factor * Central / 10.0
StdDev - StdDev(Raw, Deviation period)
Raw = 2.0 * Max(Abs(High-MA), Abs(Low-MA)) / MA
MA - MA(Close, MA period, MA method)
```

![](https://c.mql5.com/18/287/Auto_Envelope__1.png)
