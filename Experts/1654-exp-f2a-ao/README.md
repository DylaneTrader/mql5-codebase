# Exp_F2a_AO

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-05-06T07:03Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1654
- **Fichiers** : `exp_f2a_ao.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `f2a_ao.mq5`

> Trading system using the F2a_AO semaphore, signal indicator.

## Description

Trading system using the [F2a\_AO](/en/code/1652) semaphore, signal indicator. The signals taken from the indicator are subject to the additional filtering.

The direction of the close candlestick of the higher timeframe serves as a filter. The Expert Advisor has two input parameters for this candlestick.

```

//+----------------------------------------------+
//| Input parameters for the trend candlestick   |
//+----------------------------------------------+
input ENUM_TIMEFRAMES Inp_Timeframe=PERIOD_D1;     //the trend candlestick timeframe
input uint TrendBar=1;                             //the trend bar index
```

Place F2a\_AO.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

It should be considered that the TradeAlgorithms.mqh library file is designed to use Expert Advisors by brokers who offer **nonzero spread** and ability to set Stop Loss and Take Profit **simultaneously opening** a position. Other variants of this library can be downloaded from [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals in the chart.](https://c.mql5.com/18/259/nTesterGraph__3.png "Fig. 1. The instances of history of deals in the chart.")

Fig. 1. The instances of history of deals in the chart

Testing results for 2011 at USDCHF H12:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/5TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
