# Exp_AdaptiveRenko

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-12T12:18Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1188
- **Fichiers** : `exp_adaptiverenko.mq5`, `tradealgorithms.mqh`, `adaptiverenko.mq5`

> The Exp_AdaptiveRenko Expert Advisor drawn on the basis of the NRTR of the AdaptiveRenko indicator

## Description

The Exp\_AdaptiveRenko Expert Advisor drawn on the basis of the NRTR of the [AdaptiveRenko](/en/code/1177) indicator. A signal to perform a deal is formed at bar closing if the histogram changes the direction.

Place AdaptiveRenko.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/6TesterGraph__9.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

 Testing results for 2011 at EURAUD H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/vTesterGraphReport__1.png "Fig. 2. Charts of testing results")

**Fig. 2. Chart of testing results**
