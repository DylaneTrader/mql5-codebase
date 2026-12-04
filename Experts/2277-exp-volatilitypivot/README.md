# Exp_VolatilityPivot

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-05-13T10:18Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2277
- **Fichiers** : `exp_volatilitypivot.mq5`, `tradealgorithms.mqh`, `volatilitypivot.mq5`

> A trading system that uses the VolatilityPivot NRTR indicator.

## Description

A trading system that uses the [VolatilityPivot](/en/code/2276) NRTR indicator.

Trade decisions are made when colored cruciate labels appear, if their direction is the same as the direction of deals.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [TradeAlgorithms](/en/code/1578).

For a correct operation of the EA, place the compiled indicator file VolatilityPivot.ex5 to terminal\_data\_folder\MQL5\Indicators.

![Figure 1 The instances of history of deals on the chart.](https://c.mql5.com/18/261/Exp_VolatilityPivot_MQL5_Trade_Signals__2.png "Figure 1 The instances of history of deals on the chart.")

Figure 1 The instances of history of deals on the chart.

Testing results for 2013 at XAUUSD H4:

![Figure 2. Chart of testing results](https://c.mql5.com/18/261/Exp_VolatilityPivot_MQL5_Test_Results__2.png "Figure 2. Chart of testing results")

Figure 2. Chart of testing results
