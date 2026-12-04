# Exp_RAVI_Histogram

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-09-19T12:38Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16100
- **Fichiers** : `Exp_RAVI_Histogram.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `RAVI_Histogram.mq5`

> The Exp_RAVI_Histogram breakout trading system based on the signals of the RAVI_Histogram oscillator.

## Description

The Exp\_RAVI\_Histogram breakout trading system based on the signals of the [RAVI\_Histogram](/en/code/16082) oscillator. The signal is formed when a bar is closing, if the indicator breaks through the overbought level form below or the oversold level from above.

This Expert Advisor requires the compiled indicator file RAVI\_Histogram.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/192/8TesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2015 on GBPJPY H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/192/iTesterGraphReport__3.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
