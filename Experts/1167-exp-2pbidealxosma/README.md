# Exp_2pbIdealXOSMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-12T10:03Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1167
- **Fichiers** : `exp_2pbidealxosma.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `2pbidealxosma.mq5`

> The Exp_2pbIdealXOSMA Expert Advisor is drawn on the basis of the 2pbIdealXOSMA indicator.

## Description

The Exp\_2pbIdealXOSMA Expert Advisor is drawn on the basis of [2pbIdealXOSMA](/en/code/1164) indicator. A signal to perform a deal is formed at bar closing if the histogram changes the direction.

Place 2pbIdealXOSMA.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/vTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

 Testing results for 2011 at USDCHF H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/qTesterGraphReport__1.png "Fig. 2. Charts of testing results")

Fig. 2. Charts of testing results
