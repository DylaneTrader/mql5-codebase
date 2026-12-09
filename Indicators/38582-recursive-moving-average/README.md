# Recursive Moving Average

- **Catégorie** : Indicators
- **Auteur** : [Carlos Albert Barbero Marcos](https://www.mql5.com/en/users/galafron)
- **Publié** : 2022-03-16T09:02Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/38582
- **Fichiers** : `RecursiveMA.mq5`

> Recursive Moving Average calls itself a number of times in order to reach the appropriate smoothing. For instance DEMA and TEMA indicators are recursive exponential moving averages. The goal is to remove the loop limit while still running fast. In addition a trigger line provides the trading signal.

## Description

Recursive Moving Average calls itself a number of times in order to reach the appropriate smoothing. For  instance DEMA and TEMA indicators are recursive exponential moving averages.  The goal is to remove the loop limit while still running fast. In addition a trigger line provides the trading signal.

Parameters define:

* regular period
* number of iterations: the higher the smoother
* smoothing method: exponential or smoothing only in order to keep it fast
* optional drawing of an arrow at signal

![](https://c.mql5.com/18/195/recursc__4.png)

It sports two features\_

* the trigger line: it  equals average sum of smoothing iterations, the crossing of both lines signals a trade
* Optional drawing of arrow at signal.

As a rule of thumb, parameters should result not in overwhelming the chart with signals

![](https://c.mql5.com/18/195/RecuEURUSDM1__1.png)
