# Elder_Impulse_System

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:08Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22619
- **Fichiers** : `Elder_Impulse_System.mq5`

> Elder Impulse System indicator

## Description

Elder Impulse System signal indicator is Alexander Elder's impulse system. The system uses the slope of the exponential moving average and the MACD histogram to classify trends.

The indicator has three input parameters:

* **EMA period**
* **MACD fast EMA period**
* **MACD slow EMA period**

The system has four types:

1. EMA is rising, MACD histogram is rising: the signal is 'Long or stand aside, no shorting'
2. EMA is falling, MACD histogram is falling: the signal is 'Short or stand aside, no buying'
3. EMA is rising, MACD histogram is falling: the signal is 'Either long or short'
4. EMA is falling, MACD histogram is rising: the signal is 'Either long or short'

Three signals can be retrieved from four states:   
**Long or stand aside, no shorting**,   
**Short or stand aside, no buying** and   
**Either long or short**.   
These signals are displayed by the indicator.

![](https://c.mql5.com/18/289/Elder_Impulse_System_2__1.png)

![](https://c.mql5.com/18/289/Elder_Impulse_System_3__1.png)

![](https://c.mql5.com/18/289/Elder_Impulse_System_4__1.png)
