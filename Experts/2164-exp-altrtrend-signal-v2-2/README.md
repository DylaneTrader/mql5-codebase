# Exp_AltrTrend_Signal_v2_2

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-03-25T15:20Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2164
- **Fichiers** : `exp_altrtrend_signal_v2_2.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `altrtrend_signal_v2_2.mq5`

> A trading system using the AltrTrend_Signal_v2_2 semaphore signal indicator.

## Description

A trading system using the [AltrTrend\_Signal\_v2\_2](/en/code/2064) semaphore signal indicator. Trade decisions are made when colored arrow appear, if their direction is the same as the direction of deals.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **with position opening**. You can download more variants of the library at the following link: [TradeAlgorithms](/en/code/1578).

The generated Expert Advisor requires the compiled file of the indicator AltrTrend\_Signal\_v2\_2.ex5. Place it to the terminal\_data\_folder\MQL5\Indicators.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/260/mTesterGraph__1.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart

Testing results for 2013 at USDJPY H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/260/bTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
