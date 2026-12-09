# Price period SMA

- **Catégorie** : Indicators
- **Auteur** : [Lilita Bogachkova](https://www.mql5.com/en/users/forexmen2013)
- **Publié** : 2021-12-02T14:24Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/37360
- **Fichiers** : `Price_period_SMA.mq5`

> The indicator calculates the average price for the specified period.

## Description

To calculate the average price, you can specify the periods H1 and D1. For example, the D1 average price allows you to track whether the price of a certain financial instrument is above or below the average price. The same is with H1, which indicates a price trend reversal much faster.

The indicator has only three calculated input parameters:

```
input string               _symbolName    ="0";             // Symbol, 0 = take a symbol from the chart
input ENUM_USE_SMA         _useSMA        =HOUR_SMA;        // Use moving average
input ENUM_APPLIED_PRICE   _appliedPrice  =PRICE_WEIGHTED;  // Price
```

1. Symbol for calculations;
2. The time period for which the average price is calculated;
3. Applied price.

It is recommended to use from M1 to M30, M1 is the most informative time scale.

[![AUDUSDM1](https://c.mql5.com/18/195/AUDUSDM1__5.png "AUDUSDM1")](https://c.mql5.com/18/195/AUDUSDM1__4.png "https://c.mql5.com/18/101/AUDUSDM1__2.png")

You can also compare different financial instruments on the same price chart.

For example, EURUSD and USDCAD, M15.

[![EURUSDM15](https://c.mql5.com/18/195/EURUSDM15__5.png "EURUSDM15")](https://c.mql5.com/18/195/EURUSDM15__4.png "https://c.mql5.com/18/101/EURUSDM15__2.png")

The indicator also allows you to see the resistance / support levels of the daily average price.

[![NZDUSDM1](https://c.mql5.com/18/195/NZDUSDM1__5.png "NZDUSDM1")](https://c.mql5.com/18/195/NZDUSDM1__4.png "https://c.mql5.com/18/101/NZDUSDM1__2.png")
