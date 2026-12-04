# Exp_KalmanFilter

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-11-02T15:53Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13895
- **Fichiers** : `exp_kalmanfilter.mq5`, `tradealgorithms.mqh`, `kalmanfilter.mq5`

> The Exp_KalmanFilter Expert Advisor is based on the KalmanFilter indicator color change.

## Description

The Exp\_KalmanFilter Expert Advisor is based on the [KalmanFilter](/en/code/762) indicator color change. The signal is formed when a bar is closing if there is change in color of the indicator line.

This Expert Advisor requires the compiled indicator file KalmanFilter.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/273/dTesterGraph__5.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 at USDJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/273/xTesterGraphReport_en__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
