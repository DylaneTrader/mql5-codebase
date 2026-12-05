# Exp_VininI_Trend

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-07T15:45Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1365
- **Fichiers** : `exp_vinini_trend.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `vinini_trend.mq5`

> The Exp_VininI_Trend trading system is based on change of the trend direction displayed by the VininI_Trend indicator.

## Description

The Exp\_VininI\_Trend trading system is based on change of the trend direction displayed by the [VininI\_Trend](/en/code/1358) indicator.

A signal to perform a deal is formed at bar closing depending on the chosen algorithm of forming signals with the input parameter:

```
input AlgMode Mode=BREAKDOWN;     //the algorithm to enter the market
```

Two variants of the algorithm are possible:

1. the breakthrough of UpLevel and DnLevel levels of the indicator;
2. change of the indicator direction.

Place VininI\_Trend.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/9TesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at NZDUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/mTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
