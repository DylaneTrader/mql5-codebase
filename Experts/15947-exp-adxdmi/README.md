# Exp_ADXDMI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-10-10T14:56Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15947
- **Fichiers** : `Exp_ADXDMI.mq5`, `TradeAlgorithms.mqh`, `ADXDMI.mq5`

> The Exp_ADXDMI trading system based on the signals of the ADXDMI oscillator.

## Description

The Exp\_ADXDMI trading system based on the signals of the [ADXDMIM](/en/code/15675) oscillator. The signal is formed when a bar is closing if there is crossing of the main and signal lines of the indicator, and if there is a change in the indicator cloud color.

This Expert Advisor requires the compiled indicator file ADXDMI.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/277/nTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2015 on GBPJPY H8:

![Fig. 2. Testing results chart](https://c.mql5.com/18/277/zTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
