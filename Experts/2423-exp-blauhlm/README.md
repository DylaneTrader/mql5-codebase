# Exp_BlauHLM

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-01-21T13:26Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2423
- **Fichiers** : `exp_blauhlm.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `blauhlm.mq5`

> This trading system uses BlauHLM oscillator.

## Description

This trading system uses [BlauHLM](/en/code/2421) oscillator.

A trade decision is made when the histogram changes direction, at the breakthrough of the zero line or when the color of the signal line cloud changes.

The following input parameter is used for selecting an entry algorithm option:

```
input AlgMode Mode=twist;    // Algorithm for market entering
```

For a correct operation of the EA, place the compiled indicator file BlauHLM.ex5 to the terminal\_data\_older\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **while opening the position**. Other variants of this library can be downloaded from [TradeAlgorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/261/bTesterGraph__1.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart.

Testing results for 2013 at USDJPY H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/261/pTesterGraphReport__2.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
