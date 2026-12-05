# Exp_MovingAverage_FN

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-25T11:31Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1317
- **Fichiers** : `exp_movingaverage_fn.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `movingaverage_fn.mq5`

> The Expert Advisor is drawn on the basis of changing the direction of the MovingAverage_FN (digital hybrid and analog filtering indicator).

## Description

The Exp\_Moving Average\_FN is drawn on the basis of changing the direction of the universal MA [Moving Average\_FN](/en/code/1316). A signal to perform a deal is formed at bar closing when the Moving Average changes the direction.

Place Moving Average\_FN.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/sTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart

 Testing results for 2011 at USDCHF H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/uTesterGraphReport__3.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
