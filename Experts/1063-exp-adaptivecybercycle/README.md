# Exp_AdaptiveCyberCycle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-03T09:51Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1063
- **Fichiers** : `exp_adaptivecybercycle.mq5`, `tradealgorithms.mqh`, `adaptivecgoscillator.mq5`, `adaptivecybercycle.mq5`, `adaptivervi.mq5`, `cybercycle.mq5`

> The Expert Advisor Exp_AdaptiveCyberCycle is built on the basis of the Adaptive Cyber Cycle indicator. The signal is formed when a bar is closing if there is crossing of indicator and its signal line.

## Description

The Expert Advisor Exp\_AdaptiveCyberCycle is built on the base of indicator [Adaptive Cyber Cycle](/en/code/567). The signal is formed when a bar is closing if there is crossing of indicator and its signal line. In input parameters of the Expert Advisor is possibility to use the expert Advisor with the same indicators [Adaptive CG Oscillator](/en/code/568), [CyberCycle](/en/code/539) and [Adaptive RVI](/en/code/539).

Place AdaptiveCyberCycle.ex5, CyberCycle.ex5, AdaptiveRVI.ex5, AdaptiveCGOscillator.ex5 and [CyclePeriod.ex5](/en/code/562)   complied files to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/257/qTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2011 at EURCHF H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/257/5TesterGraphReport__1.png "Fig. 2. Charts of testing results")

Fig. 2. Charts of testing results
