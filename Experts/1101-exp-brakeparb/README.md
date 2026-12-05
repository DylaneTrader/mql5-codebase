# Exp_BrakeParb

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-05T10:48Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1101
- **Fichiers** : `exp_brakeparb.mq5`, `brakeparb.mq5`

> The trading system based on the signals taken from the BrakeParb semaphore, signal, trend indicator

## Description

The Expert Advisor Exp\_BrakeParb based on the signals taken from the [BrakeParb](/en/code/985) semaphore, signal, trend indicator. A signal to perform a deal is formed at bar closing when the indicator reverses, its color changes and a big color dot appears.

Place BrakeParb.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/7TesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at NZDUSD H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/fTesterGraphReport__1.png "Fig. 2. Charts of testing results")

**Fig. 2. Charts of testing results**
