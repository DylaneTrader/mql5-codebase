# Bollinger Bands as Support & Resistance

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-07T17:01Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14992
- **Fichiers** : aucun

> Example of Buy Limit & Sell Limit pending orders with Bollinger Bands.

## Description

Bollinger Bands as Support & Resistance Using Pending Orders:

* It will use the upper BB edge as Sell pending order & lower BB edge to place the Buy pending order.
* The central SMA line of the BB will be used to close the opened positions as enough.

It is not profitable, it is just an example for coding Forex robots.

It is trading only on time frame 15 minutes as you can see in the code below:

```
//+------------------------------------------------------------------+
//|   expert OnTick function                                         |
//+------------------------------------------------------------------+
void OnTick()
  {
   BB_UPPER   = iBands(NULL ,PERIOD_M15 ,BB_period ,BB_dev ,0 ,PRICE_CLOSE ,MODE_UPPER ,0);
   BB_SMA     = iBands(NULL ,PERIOD_M15 ,BB_period ,BB_dev ,0 ,PRICE_CLOSE ,MODE_SMA   ,0);
   BB_LOWER   = iBands(NULL ,PERIOD_M15 ,BB_period ,BB_dev ,0 ,PRICE_CLOSE ,MODE_LOWER ,0);
............
.
.
.
  }
```

You can change the period above from PERIOD\_M15 to PERIOD\_CURRENT or by using the ENUM\_TIMEFRAMES

![](https://c.mql5.com/18/275/0_5__1.png)

![](https://c.mql5.com/18/275/1__2.gif)

### Recommendations

* This example is only for coders who are interested in automated trading source codes.
* Using this example in real account is not recommended.
* Take care!
