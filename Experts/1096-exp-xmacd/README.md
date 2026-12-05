# Exp_XMACD

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-05T10:47Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1096
- **Fichiers** : `exp_xmacd.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorxmacd.mq5`, `xmacd.mq5`

> The Expert Advisor Exp_XMACD based on the signals received from the XMACD universal histogram.

## Description

The Expert Advisor Exp\_XMACD based on the signals received from the [XMACD](/en/code/509) universal histogram. The signal is formed when a bar is closing if there is breakthrough in MACD histogram of a zero level or there is change in histogram direction or signal line and if also is breakthrough in signal line histogram (depending on the options selected in the input parameter Mode).

Place XMACD.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/6TesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2011 at EURAUD H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/iTesterGraphReport__2.png "Fig. 2. Charts of testing results")

Fig. 2. Charts of testing results
