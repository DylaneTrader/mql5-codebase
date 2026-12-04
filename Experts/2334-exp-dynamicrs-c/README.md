# Exp_DynamicRS_C

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-06-02T11:10Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2334
- **Fichiers** : `exp_dynamicrs_c.mq5`, `tradealgorithms.mqh`, `dynamicrs_c.mq5`

> A trading system that uses the DynamicRS_C indicator.

## Description

A trading system that uses the [DynamicRS\_C](/en/code/2329) indicator.

A trade decision is made when the direction of the indicator movement changes.

For a correct operation of the EA, place the compiled indicator file Exp\_DynamicRS\_C.ex5 to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Figure 1. The instances of history of deals on the chart.](https://c.mql5.com/18/261/7TesterGraph__2.png "Figure 1. The instances of history of deals on the chart.")

Figure 1. The instances of history of deals on the chart.

Testing results for 2013 at USDJPY H4:

![Figure 2. Chart of testing results](https://c.mql5.com/18/261/2TesterGraphReport__2.png "Figure 2. Chart of testing results")

Figure 2. Chart of testing results
