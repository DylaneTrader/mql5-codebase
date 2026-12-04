# Exp_BlauTSStochastic

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-01-31T15:01Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2035
- **Fichiers** : `exp_blautsstochastic.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `blautsstochastic.mq5`

> This trading system uses the BlauTSStochastic oscillator.

## Description

This trading system uses the [BlauTSStochastic](/en/code/2028) oscillator.

A trade decision is made when the histogram changes direction, at the breakthrough of the zero line or when the color of the signal line cloud changes.

The following input parameter is used for selecting an entry algorithm option:

```
input AlgMode Mode=twist;  // The algorithm for entering the market
```

For a correct operation of the EA, place the compiled indicator file BlauTSStochastic.ex5 to the terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **with position opening**. Other variants of this library can be downloaded from [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart. ](https://c.mql5.com/18/260/1TesterGraph__1.png "Fig. 1. The instances of history of deals on the chart. ")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2012-2013 at GBPUSD H4:

![Fig. 2. Chart of testing results ](https://c.mql5.com/18/260/wTesterGraphReport__1.png "Fig. 2. Chart of testing results ")

Fig. 2. Chart of testing results
