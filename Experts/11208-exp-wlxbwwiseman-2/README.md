# Exp_wlxBWWiseMan-2

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-06-25T16:57Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/11208
- **Fichiers** : `exp_wlxbwwiseman-2.mq5`, `tradealgorithms.mqh`, `wlxbwwiseman-2.mq5`

> The Exp_wlxBWWiseMan-2 Expert Advisor is designed using the semaphore signal indicator wlxBWWiseMan-2.

## Description

The Exp\_wlxBWWiseMan-2 Expert Advisor is designed using the semaphore signal indicator [wlxBWWiseMan-2](/en/code/7035).

A signal to trade is formed when a bar is closing if there a graphical object of the corresponding color appears.

For a correct operation of the EA, place the compiled indicator file wlxBWWiseMan-2.ex5 to terminal\_data\_older\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Figure 1 The instances of history of deals on the chart.](https://c.mql5.com/18/191/tTesterGraph__1.png "Figure 1 The instances of history of deals on the chart.")

Figure 1 The instances of history of deals on the chart.

Testing results for 2013 at USDCHF H4:

![Figure 2. Chart of testing results](https://c.mql5.com/18/191/6TesterGraphReport__1.png "Figure 2. Chart of testing results")

Figure 2. Chart of testing results
