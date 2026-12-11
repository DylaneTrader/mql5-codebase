# Channel design indicator

- **Catégorie** : Indicators
- **Auteur** : [Murilo Falleiros](https://www.mql5.com/en/users/murilofregonesi)
- **Publié** : 2018-11-08T21:03Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23132
- **Fichiers** : `ChannelDesign.mq5`

> A channel is a trading range between support and resistance levels that a stock price oscillates in for a period of time. This indicator draws the resistance and support lines based on the peaks and valleys that are found within a defined period of time.

## Description

* **Application**

The indicator can be utilized into any symbol or timeframe, there are no restrictions.

* **Inputs**

For the creation of the channel are required the definition of two inputs:

```
//--- input parameters
input int barsChannel = 200; // Channel creation length
input int barsMulti   = 5;   // Channel bars to peak/valley
```

The "barsChannel" input defines the length of the channel that will be created, or, in other words, the number of bars that composes the channel.

The "barsMulti" input represents the amount of bars that are taken into account for the evaluation of peaks and valleys. The total number of bars that are considered in this evaluation is equal to 'barsMulti\*2 + 1' (e.g. if barsMulti = 2, the total number of bars considered is 5).

![Parameterization](https://c.mql5.com/18/290/Parameters__1.png "Parameterization")

Figure 1. Parameterization

* **Remarks**

Two indicator buffers are defined, one per trendline. The resistance buffer index is set as '0', while the support buffer index is set as '1'. Remember to consider this during the indicator reading process.

```
//--- indicator buffers mapping
   SetIndexBuffer(0,resiBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,suppBuffer,INDICATOR_DATA);
```
