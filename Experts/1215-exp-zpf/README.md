# Exp_ZPF

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-12T13:13Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1215
- **Fichiers** : `exp_zpf.mq5`, `smoothalgorithms.mqh`, `zpf.mq5`

> Trading system using the zero point indicator.

## Description

Trading system using the [Zero Point Force](/en/code/1202) zero point indicator. A signal to perform a deal is formed at bar closing when the cloud color of the indicator changes.

Place ZPF.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/oTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at XAUUSD H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/1TesterGraphReport__1.png "Fig. 2. Charts of testing results")

Fig. 2. Chart of testing results
