# Candle_Range_Envelop

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-11-20T12:53Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22938
- **Fichiers** : `Candle_Range_Envelop.mq5`

> Candle Range Envelop indicator

## Description

Candle Range Envelop indicator displays candle length, average length for a period and two envelopes forming minimum and maximum values channel as a color histogram.

It has eight adjustable parameters:

* **Range period** - averaging range period
* **Signal period** - signal (central) line period
* **Deviation period** - deviation calculation period for calculating the channel
* **Deviation multiplier** - channel width
* **Percent top envelope** - upper envelope deviation percentage
* **Percent bottom envelope** - lower envelope deviation percentage
* **Envelop method** - envelope calculation method

+ **Deviation** - standard deviation
+ **Percentage** - percentage of the deviation set in the **Percent top envelope** and **Percent bottom envelope** parameters

* **Price method** - candle length calculation method

+ **High/Low** - size of a candle with wicks
+ **Open/Close** - candle body size

*Histogram columns corresponding to candles, the size of which is within the channel, are colored gray.  
Histogram columns corresponding to candles, the size of which exceeds the upper channel envelope, are colored green.  
Histogram columns corresponding to candles, the size of which is less than the lower channel envelope, are colored red.*

![](https://c.mql5.com/18/289/Candle_Range_Envelop__1.png)
