# Exp_RSIOMA_V2

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-03-17T15:47Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2158
- **Fichiers** : `exp_rsioma_v2.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `rsioma_v2.mq5`

> Trading system using the RSIOMA_V2 indicator.

## Description

Trading system using the [RSIOMA\_V2](/en/code/2136) indicator.

A trade decision is made when the fast envelope of the colored cloud changes direction, at the breakthrough of the oversold or overbought level, or when the color of the signal line cloud changes.

The following input parameter is used for selecting an entry algorithm option:

```
input AlgMode Mode=breakdown;      // An algorithm for market entering
```

The Expert Advisor requires the compiled indicator file RSIOMA\_V2.ex5. Place it to terminal\_data\_directory\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **with position opening**. You can download more variants of the library at the following link: [TradeAlgorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/260/zTesterGraph__1.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart.

Testing results for 2013 on USDCHF H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/260/Expert_Advisor_Exp_RSIOMA_V2_MQL5_History_Test_Results__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
