# Exp_Bezier

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-11-21T15:19Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1073
- **Fichiers** : `exp_bezier.mq5`, `tradealgorithms.mqh`, `bezier.mq5`

> The trading system based on the change in the direction of a universal Bezier curve.

## Description

The Exp\_Bezier Expert Advisor is based on the change in the direction of a universal [Bezier](/en/code/774) curve. A signal for a transaction forms when a bar is closing, provided that the curve direction has changed.

Proper operation of the generated Expert Advisor requires the compiled indicator file Bezier.ex5 to be placed in terminal\_data\_directory\MQL5\Indicators.

Tests shown below were run using the default input parameters of the Expert Advisor. Stop Loss and Take Profit were not used during the tests.

![Fig. 1. Examples of deals on a chart](https://c.mql5.com/18/186/nTesterGraph.png "Fig. 1. Examples of deals on a chart")

**Fig. 1.** **Examples of transactions in the chart**

 Testing results for AUDUSD H4 over 2011:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/186/zTesterGraphReport.png "Fig. 2. Chart of testing results")

**Fig. 2.** **Testing results chart**
