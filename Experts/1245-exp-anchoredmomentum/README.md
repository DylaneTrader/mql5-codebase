# Exp_AnchoredMomentum

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-19T11:19Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1245
- **Fichiers** : `exp_anchoredmomentum.mq5`, `tradealgorithms.mqh`, `anchoredmomentum.mq5`

> Trading system using the AnchoredMomentum indicator

## Description

Trading system using the [AnchoredMomentum](/en/code/1233) indicator. A signal to perform a deal is formed at bar closing when there is breakthrough of high or low level indicator. Exit from the deal is performed either by a pending order, or by changing color of the indicator from pink to green or vice versa.

Place AnchoredMomentum.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/186/eTesterGraph.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

 Testing results for 2011 at AUDUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/186/hTesterGraphReport.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results.**
