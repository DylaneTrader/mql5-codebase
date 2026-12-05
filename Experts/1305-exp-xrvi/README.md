# Exp_XRVI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-21T12:36Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1305
- **Fichiers** : `exp_xrvi.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `xrvi.mq5`

> Trading system using the crossing of the XRVI oscillator with its signal line.

## Description

Trading system using the XRVI indicator. A signal to perform a deal is formed at bar closing when there is crossing of oscillator and its signal line.

Place XRVI.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/6TesterGraph__11.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart

 Testing results for 2011 at XAUUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/wTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
