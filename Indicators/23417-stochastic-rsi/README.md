# Stochastic_RSI

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T08:48Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23417
- **Fichiers** : `Stochastic_RSI.mq5`

> Indicator Stochastic RSI

## Description

Indicator Stochastic RSI is a stochastic calculated on the data of Relative Strength Index (RSI)

It has six adjustable parameters:

* **Stochastic %K period** - stochastic %K line calculation period
* **Stochastic %D period** - stochastic %D line calculation period
* **Stochastic slowing** - stochastic slowing calculation period
* **RSI period** - RSI calculation period
* **Overbought** - overbought level
* **Oversold** - oversold level

Calculations:

SK = AvgSKI  
SD = AvgSK

where:

AvgSKI = SMA(SKI,Stochastic slowing)  
AvgSK  = SMA(SK, Stochastic %D period)

SKI = (RSI - Min) / (Max-Min) \* 100.0  
Max, Min - the highest and the lowest values of RSI within the range of Stochastic %K period

RSI - Relative Strength Index(Close, RSI period)

![](https://c.mql5.com/18/290/Stochastic_RSI__1.png)
