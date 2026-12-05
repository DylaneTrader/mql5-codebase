# Exp_MultiTrend_Signal_KVN

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-14T12:00Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1392
- **Fichiers** : `exp_multitrend_signal_kvn.mq5`, `tradealgorithms.mqh`, `multitrend_signal_kvn.mq5`

> The trading system based on the indicator by Vladimir Korykin

## Description

The Exp\_MultiTrend\_Signal\_KVN trading system is based on changes of the trend direction displayed by the [MultiTrend\_Signal\_KVN](/en/code/1391) indicator. The signal is formed when a bar is closing if there has been the emergence of the next indicator arrow.

Place MultiTrend\_Signal\_KVN.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/mTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

 Testing results for 2011 at EURAUD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/wTesterGraphReport__1.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
