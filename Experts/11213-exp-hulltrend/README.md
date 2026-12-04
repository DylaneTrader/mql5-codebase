# Exp_HullTrend

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-07-08T11:39Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/11213
- **Fichiers** : `exp_hulltrend.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `hulltrend.mq5`

> The Exp_HullTrend Expert Advisor is based on the signals of the trend indicator HullTrend.

## Description

The Exp\_HullTrend Expert Advisor is based on the signals of the trend indicator [HullTrend](/en/code/8904).

The signal is formed when a bar is closing if there is change in cloud color of the indicator.

For a correct operation of the EA, place the compiled indicator file HullTrend.ex5 to terminal\_data\_older\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Figure 1 The instances of history of deals on the chart.](https://c.mql5.com/18/270/picture__4.png "Figure 1 The instances of history of deals on the chart.")

Figure 1 The instances of history of deals on the chart.

Testing results for 2013 at USDJPY H4:

![Figure 2. Chart of testing results](https://c.mql5.com/18/270/yTesterGraphReport__1.png "Figure 2. Chart of testing results")

Figure 2. Chart of testing results
