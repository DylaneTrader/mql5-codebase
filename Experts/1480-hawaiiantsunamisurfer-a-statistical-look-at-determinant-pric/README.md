# HawaiianTsunamiSurfer, a statistical look at determinant price explosions

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2013-01-24T05:27Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1480
- **Fichiers** : `hawaiiantsunamisurfer.mq5`

> This system, based on Momentum indicator, assumes that very strong price movements are determinant. It consists in riding the appearing tsunamis, for instance, an important US Nonfarm Payrolls release. HawaiianTsunamiSurfer works well on AUDUSD, USDJPY and EURUSD.

## Description

It is a fact that:

1. People react in a particular way to price explosions in a given market.
2. Prices never go in a straight line, they move in trends.
3. Sudden heavy movements often produce strong retracements.

HawaiianTsunamiSurfer.mq5 combines the premises above in order to identify the price level that is most likely to be retracted when an exceptional wave appears in USD based pairs. It works well on AUDUSD, USDJPY and EURUSD, and with a lower performance on USDCHF and GBPUSD. This EA relies on Momentum indicator. There are no inputs to be changed because they have already been calculated and optimized so that they are transparent to the user. Those optimized inputs are inside the EA's code:

```
// The following inputs are transparent to the user, they are optimized! 
// This EA is very sensible to inputs. Please, don't change them unless you are sure about what you do.

int stopLoss = 700; 
int takeProfit = 500; 
double tsunamiStrength = 0.24;
double size = 0.1;
```

The figure below illustrates a tsunami retracement on AUDUSD when Momentum indicator is lower than 99.76.

![A tsunami on AUDUSD](https://c.mql5.com/18/187/AUDUSD-tsunami.jpg "A tsunami on AUDUSD")

This is the EA's performance on USDJPY from 2009 to 2012, both included.

![USDJPY performance from 2009 to 2012](https://c.mql5.com/18/187/USDJPY-2009-2012.png "USDJPY performance from 2009 to 2012")

**Recommendations:**

Please, run your experiments on AUDUSD, USDJPY and EURUSD, observe the results obtained and draw your own conclusions.

This robot has been developed exclusively for learning purposes, please, use it at your own risk.
