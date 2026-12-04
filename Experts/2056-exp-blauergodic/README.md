# Exp_BlauErgodic

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-03-11T13:37Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2056
- **Fichiers** : `exp_blauergodic.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `blauergodic.mq5`

> This trading system uses the BlauErgodic oscillator.

## Description

This trading system uses the [BlauErgodic](/en/code/2053) oscillator.

A trade decision is made when the histogram changes direction, at the breakthrough of the zero line or when the color of the signal line cloud changes.

The following input parameter is used for selecting an entry algorithm option:

```
input AlgMode Mode=twist;    // Algorithm for market entering
```

For a correct operation of the EA, place the compiled indicator file BlauErgodic.ex5 to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. Other variants of this library: [TradeAlgorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/260/Blau_Ergodic_Trade_Signals_MQL5__1.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart

Testing results for 2012-2013 at EURUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/260/Blau_Ergodic_Test_Results_MQL5__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
