# Exp_ColorJVariation

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-24T14:14Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1315
- **Fichiers** : `exp_colorjvariation.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorjvariation.mq5`

> Trading system using the Exp_ColorJVariation oscillator.

## Description

Trading system using the [ColorJVariation](/en/code/422) oscillator. A signal to perform a deal is formed at bar closing when the indicator changes color.

Place ColorJVariation.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/qTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart

Testing results for 2011 AUDUSD Daily:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/aTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
