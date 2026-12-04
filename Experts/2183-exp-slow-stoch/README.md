# Exp_Slow-Stoch

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-03-27T10:18Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2183
- **Fichiers** : `exp_slow-stoch.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `slow-stoch.mq5`

> A trading system that uses the smoothed Slow-Stoch stochastic.

## Description

This trading system uses the [Slow-Stoch](/en/code/2179) oscillator.

A trade decision is made when the stochastic changes direction, at the breakthrough of level 50 or when the color of the signal line cloud changes.

The following input parameter is used for selecting an entry algorithm option:

```
input AlgMode Mode=twist;    // Algorithm for market entering
```

For a correct operation of the EA, place the compiled indicator file Slow-Stoch.ex5 to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. Other variants of this library can be downloaded from [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Figure 1 The instances of history of deals on the chart.](https://c.mql5.com/18/260/iTesterGraph__1.png "Figure 1 The instances of history of deals on the chart.")

Figure 1 The instances of history of deals on the chart

Testing results for 2013 at EURUSD H4:

![Figure 2. Chart of testing results](https://c.mql5.com/18/260/5TesterGraphReport__3.png "Figure 2. Chart of testing results")

Figure 2. Chart of testing results
