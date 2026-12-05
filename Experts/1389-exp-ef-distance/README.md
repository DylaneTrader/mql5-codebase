# Exp_EF_distance

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-08T14:46Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1389
- **Fichiers** : `exp_ef_distance.mq5`, `exp_ef_distance_.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `ef_distance.mq5`, `flat-trend.mq5`

> The trading system based on change of the trend direction displayed by the EF_distance indicator and force of the trend determined by the Flat-Trend indicator.

## Description

The Exp\_EF\_distance trading system is based on changes of the trend direction displayed by the [EF\_distance](/en/code/1362) indicator.

The signal is formed when a bar is closing depending on the change of the Moving Average direction displayed by the indicator.

To eliminate triggering of the Expert Advisor on the flat the [Flat-Trend](/en/code/1303) volatility indicator with three states which level determines whether there is enough trend force to open position. Deals filtering performs by the input parameter of the Expert Advisor

```
input Volatility Volatil=V3;                //The size of volatility to perform deal
```

The deals filtering carried out only by the entry, exits are without filtering.

Place EF\_distance.ex5 and Flat-Trend.ex4 compiled files to the terminal\_data\_folder\MQL5\Indicators.

The Exp\_EF\_distance\_ Expert Advisor is the same Expert Advisor but without use of volatility indicator!

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/8TesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at EURAUD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/eTesterGraphReport__2.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
