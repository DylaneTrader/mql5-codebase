# TIA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:28Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22922
- **Fichiers** : `TIA.mq5`

> The Trend Interruption Average indicator

## Description

Trend Interruption Average displays three lines:

1. the average number of consecutive rising candlestick Close prices (uptrend)
2. the average number of consecutive falling candlestick Close prices (downtrend)
3. the difference of these two streams

It has two input parameters:

* **Period** - averaging period
* **Method** - averaging calculation method

Calculation:

Up = AvgUp

Down = AvgDown

Difference = AvgUp - AvgDown

where:

AvgUp - MA(Up, Period, Method)

AvgDown - MA(Down, Period, Method)

* If Close > PrevClose  
  Up = PrevUp+1  
  Down = 0

* If Close < PrevClose  
  Down = PrevDown+1  
  Up = 0

![](https://c.mql5.com/18/289/TIA__1.png)
