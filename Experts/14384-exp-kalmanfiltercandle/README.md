# Exp_KalmanFilterCandle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-01-20T10:19Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14384
- **Fichiers** : `exp_kalmanfiltercandle.mq5`, `tradealgorithms.mqh`, `kalmanfilter.mq5`, `kalmanfiltercandle.mq5`

> The Expert Advisor Exp_KalmanFilterCandle based on signals of the KalmanFilterCandle indicator.

## Description

The Expert Advisor Exp\_KalmanFilterCandle based on signals of the indicator [KalmanFilterCandle](/en/code/14379). The signal is formed when a bar is closing if there is change in candlestick color of the indicator.

Place KalmanFilter.ex5 and KalmanFilterCandle.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/274/lTesterGraph__3.png "Fig. 1. Trade examples on the chart")

Fig. 1. Trade examples on the chart

Testing results for 2014 on USDJPY H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/274/xTesterGraphReport__2.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
