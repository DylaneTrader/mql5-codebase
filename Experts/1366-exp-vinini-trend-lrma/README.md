# Exp_VininI_Trend_LRMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-07T15:45Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1366
- **Fichiers** : `exp_vinini_trend_lrma.mq5`, `exp_vinini_trend_lrma_.mq5`, `indicatorsalgorithms.mqh`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `changeofvolatility.mq5`, `vinini_trend_lrma.mq5`

> The Exp_VininI_Trend_LRMA trading system is based on changes of the trend direction displayed by the VininI_Trend_LRMA indicator.

## Description

The Exp\_VininI\_Trend\_LRMA trading system is based on changes of the trend direction displayed by the [VininI\_Trend\_LRMA](/en/code/1360) indicator.

The signal is formed when a bar is closing depending on the chosen algorithm of forming signals with the input parameter:

```
input AlgMode Mode=BREAKDOWN;     //the algorithm to enter the market
```

Two variants of the algorithm are possible:

1. The breakthrough of UpLevel and DnLevel levels of the indicator;
2. Change of the indicator direction.

To eliminate triggering of the Expert Advisor on the flat the [ChangeOfVolatility](/en/code/773) volatility indicator must be added into this Expert Advisor which level determines whether there is enough trend force to open position. Deals filtering performs by the input parameter of this indicator:

```
input uint MaxTrendLevel=60; // Trend level enough to make a deal (the range is 0/100)
```

The deals filtering carried out only by the entry, exits are without filtering.

Place VininI\_Trend\_LRMA.ex5 and ChangeOfVolatility.ex5 compiled files to the terminal\_data\_folder\MQL5\Indicators.

The Exp\_VininI\_Trend\_LRMA\_ Expert Advisor is the same Expert Advisor but without use of volatility indicator!

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/qTesterGraph__2.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

 Testing results for 2011 at USDCHF H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/kTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
