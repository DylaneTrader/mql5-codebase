# Exp_RMACD

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-12T13:13Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1207
- **Fichiers** : `exp_rmacd.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorrmacd.mq5`, `trvi.mq5`

> Trading system using the RMACD histogram.

## Description

The Exp\_RMACD Expert Advisor drawn on the signals taken from the [ColorRMACD](/en/code/1207) histogram. A signal to perform a deal is formed at bar closing when there is breakthrough of the zero level of the RMACD histogram or the direction of the histogram or signal line are changed and there is also breakthrough in signal line histogram (depending on the options selected in Mode input parameter).

Place ColorRMACD.ex5 and TRVI.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/8TesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

 Testing results for 2011 at EURJPY H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/mTesterGraphReport__1.png "Fig. 2. Charts of testing results")

Fig. 2. Chart of testing results
