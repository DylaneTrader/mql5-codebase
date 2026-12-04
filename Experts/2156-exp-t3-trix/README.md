# Exp_T3_TRIX

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-03-17T15:45Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2156
- **Fichiers** : `exp_t3_trix.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `t3_trix.mq5`

> A trading system using the T3_TRIX indicator.

## Description

A trading system using the [T3\_TRIX](/en/code/2129) indicator.

A trade decision is made when the histogram changes direction, at the breakthrough of the zero line or when the color of the signal line cloud changes.

The following input parameter is used for selecting an entry algorithm option:

```
input AlgMode Mode=twist;    // Algorithm for market entering
```

For a correct operation of the EA, place the compiled indicator file T3\_TRIX.ex5 to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [TradeAlgorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/260/cTesterGraph__1.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart.

Testing results for 2013 at EURUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/260/Test_Results_Exp_T3_Trix_Expert_Advisor_MQL5__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
