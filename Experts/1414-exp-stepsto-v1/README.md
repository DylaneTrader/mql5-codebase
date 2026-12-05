# Exp_StepSto_v1

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-18T13:00Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1414
- **Fichiers** : `exp_stepsto_v1.mq5`, `tradealgorithms.mqh`, `stepsto_v1.mq5`

> The Expert Advisor drawn on the basis of the signals of the StepSto_v1 stochastic oscillator

## Description

The Exp\_StepSto\_v1 trading system is drawn on the basis of the signals of the [StepSto\_v1](/en/code/1404) stochastic oscillator. A signal to perform a deal is formed at bar closing. To make deals the location of a purple, signal line of the indicator is used as a filter. If the signal line is higher than 50, the Expert Advisor can open only longs and close only shorts, if the signal line is below 50, then only shorts are opened and longs are closed. The signal to perform a deal is the breakdown of the orange indicator line by purple, signal line in the corresponding direction.

Place StepSto\_v1.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/hTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at XAUUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/jTesterGraphReport__5.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
