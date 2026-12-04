# Exp_TSI_DeMarker

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-01-21T13:06Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/11256
- **Fichiers** : `exp_tsi_demarker.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `tsi_demarker.mq5`

> The Exp_TSI_DeMarker EA is based on the signals of the TSI_DeMarker trend indicator.

## Description

The Exp\_TSI\_DeMarker is based on the signals of the [TSI\_DeMarker](/en/code/8904) trend indicator.

The signal is formed when a bar is closing if there is change in cloud color of the indicator.

For a correct operation of the EA, place the compiled indicator file TSI\_DeMarker.ex5 to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **while opening the position**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/191/gTesterGraph__1.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart.

Testing results for 2013 at XAUUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/191/wTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
