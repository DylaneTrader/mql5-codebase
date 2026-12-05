# Exp_CMO

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-10T09:36Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1141
- **Fichiers** : `exp_cmo.mq5`, `tradealgorithms.mqh`, `cmo.mq5`

> The trading system based on the signals taken from the CMO oscillator

## Description

The Exp\_CMO Expert Advisor based on signal entry taken from the [CMO](/en/code/784) indicator. A signal to perform a deal is formed at bar closing when the cloud indicator changes its color to the opposite.

Place CMO.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/7TesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at EURJPY H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/5TesterGraphReport__2.png "Fig. 2. Charts of testing results")

**Fig. 2. Chart of testing results**
