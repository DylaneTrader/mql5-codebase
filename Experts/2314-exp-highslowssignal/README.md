# Exp_HighsLowsSignal

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-05-19T12:02Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2314
- **Fichiers** : `exp_highslowssignal.mq5`, `tradealgorithms.mqh`, `highslowssignal.mq5`

> A trading system using the HighsLowsSignal semaphore arrow indicator.

## Description

A trading system using the [HighsLowsSignal](/en/code/2307) semaphore arrow indicator.

A trade decision is made when a star of an appropriate color and direction appears.

For a correct operation of the EA, place the compiled indicator file HighsLowsSignal.ex5 to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Figure 1 The instances of history of deals on the chart.](https://c.mql5.com/18/261/Exp_Highs_LowsSignal_Trade_Signals__2.png "Figure 1 The instances of history of deals on the chart.")

Figure 1. The instances of history of deals on the chart

Testing results for 2013 on AUDUSD H4:

![Figure 2. Chart of testing results](https://c.mql5.com/18/261/Exp_Highs_LowsSignal_Test_Results__2.png "Figure 2. Chart of testing results")

Figure 2. Chart of testing results
