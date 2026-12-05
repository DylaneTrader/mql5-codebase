# Exp_3rdGenerationXMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-11-19T12:22Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1069
- **Fichiers** : `exp_3rdgenerationxma.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `3rdgenxma.mq5`

> The Expert Advisor based on the change in the 3rdGenXMA moving average direction.

## Description

The Exp\_3rdGenerationXMA Expert Advisor is based on the change in the [3rdGenXMA](/en/code/1032) moving average direction. A signal for a transaction forms when a bar is closing, provided that the MA direction has changed.

Proper operation of the generated Expert Advisor requires the compiled indicator file 3rdGenXMA.ex5 to be placed in terminal\_data\_directory\MQL5\Indicators.

Tests shown below were run using the default input parameters of the Expert Advisor. Stop Loss and Take Profit were not used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/258/sTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

**Fig. 1. Examples of transactions in the chart**

Testing results for NZDUSD H4 over 2011:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/dTesterGraphReport__1.png "Fig. 2. Chart of testing results")

**Fig. 2. Testing results chart**
