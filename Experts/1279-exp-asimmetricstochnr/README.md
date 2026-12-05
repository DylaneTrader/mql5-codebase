# Exp_AsimmetricStochNR

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-30T10:16Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1279
- **Fichiers** : `exp_asimmetricstochnr.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `asimmetricstochnr.mq5`

> Trading system using the AsimmetricStochNR indicator.

## Description

Trading system using the [AsimmetricStochNR](/en/code/714) indicator. A signal to perform a deal is formed at bar closing if there is crossing of stochastic and its signal line.

Place AsimmetricStochNR.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/fTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at AUDUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/uTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
