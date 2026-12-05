# Exp_BuySell

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-06T07:54Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1109
- **Fichiers** : `exp_buysell.mq5`, `tradealgorithms.mqh`, `buysell.mq5`

> The trading system based on the signals taken from the BuySell semaphore, signal, trend indicator

## Description

The Expert Advisor Exp\_BuySell based on the signals taken from the [BuySell](/en/code/785) semaphore, signal, trend indicator. A signal to perform a deal is formed at bar closing when the indicator reverses, its color changes and a big color square appears.

Place BuySell.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/0TesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at USDCHF H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/4TesterGraphReport__5.png "Fig. 2. Charts of testing results")

**Fig. 2. Charts of testing results**
