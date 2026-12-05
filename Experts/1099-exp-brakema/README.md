# Exp_BrakeMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-05T10:47Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1099
- **Fichiers** : `exp_brakeexp.mq5`, `brakeexp.mq5`

> The trading system based on the signals taken from the BrakeMA semaphore, signal, trend indicator

## Description

The Expert Advisor Exp\_BrakeMA based on the signals taken from the [BrakeMA](/en/code/986) semaphore, signal, trend indicator. The signal is formed when a bar is closing if there is reversal of indicator by changing color and occurrence of a big color dot.

Place BrakeMA.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/3TesterGraph__4.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals on the chart.**

Testing results for 2011 at XAUUSD H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/4TesterGraphReport__1.png "Fig. 2. Charts of testing results")

**Fig. 2. Charts of testing results**
