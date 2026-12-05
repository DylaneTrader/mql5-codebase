# Exp_ColorMomentum_AMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-27T11:56Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1348
- **Fichiers** : `exp_colormomentum_ama.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colormomentum_ama.mq5`

> The Expert Advisor drawn on the basis of the change of direction of the ColorMomentum_AMA indicator.

## Description

The Expert Advisor drawn on the basis of the change of direction of the [ColorMomentum\_AMA](/en/code/468) indicator. A signal to perform a deal is formed at bar closing when the indicator changes direction.

Place ColorMomentum\_AMA.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/nTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

 Testing results for 2011 at EURAUD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/bTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
