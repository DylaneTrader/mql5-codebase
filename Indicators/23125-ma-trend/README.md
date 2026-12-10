# MA_Trend

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:30Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23125
- **Fichiers** : `MA_Trend.mq5`

> MA Trend indicator

## Description

The MA Trend oscillator indicator statistically compares the position of a price relative to the MAs fan, which allows to identify the current market trend. Obtained data is displayed as a colored histogram in a separate window.

It has five input parameters:

* **First MA period** - the period of the first Moving Average in the fan
* **Step** - period increase step for further Moving Averages in the fan
* **MA count** - the number of Moving Averages in the fan
* **Method** - method for calculating the Moving Averages
* **Applied price** - moving averages calculation price

Calculation:

MA\_Trend = Sum(S) / MA count

where:

* If Close is above the MA  
  S(N) = 1

* If Close is below the MA  
  S(N) = -1

N - the number of the Moving Average in the fan

MA - MovingAverage(Applied price, PeriodN, Method)

PeriodN = First MA period + Step \* N

![](https://c.mql5.com/18/290/MA_Trend__1.png)
