# Exp_OsHMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-26T10:30Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1335
- **Fichiers** : `exp_oshma.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `oshma.mq5`

> Trading system drawn on the basis of the signals taken from the OsHMA histogram.

## Description

The Exp\_OsHMA Expert Advisor drawn on the basis of the signals taken from the OsHMA histogram.

A signal to perform a deal is formed at bar closing when there is breakthrough in the OsHMA histogram zero level or the histogram changes direction (depending on the options selected in the input parameter Mode).

Place the OsHMA.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/2TesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

 Testing results for 2011 at NZDUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/gTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
