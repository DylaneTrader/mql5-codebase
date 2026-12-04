# Exp_JBrainTrend1Stop

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-01-21T13:28Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2438
- **Fichiers** : `exp_jbraintrend1stop.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `jbraintrend1stop.mq5`, `jma.mq5`

> The Exp_JBrainTrend1Stop EA is based on the signals of the NRTR indicator JBrainTrend1Stop.

## Description

The Exp\_JBrainTrend1Stop EA is based on the signals of the NRTR indicator [JBrainTrend1Stop](/en/code/758).

The signal is formed when a bar is closing if there is change in color of the indicator.

For a correct operation of the EA, place the compiled indicator files JBrainTrend1Stop.ex5 and JMA.ex5 to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **while opening the position**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/261/gTesterGraph__2.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart.

Testing results for 2013 at USDJPY H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/261/8TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
