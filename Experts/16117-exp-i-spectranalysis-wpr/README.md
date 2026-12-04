# Exp_i-SpectrAnalysis_WPR

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-09-19T12:42Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16117
- **Fichiers** : `Exp_i-SpectrAnalysis_WPR.mq5`, `dt_FFT.mqh`, `TradeAlgorithms.mqh`, `i-SpectrAnalysis_WPR.mq5`

> The Exp_i-SpectrAnalysis_WPR Expert Advisor is based on change of direction of the i-SpectrAnalysis_WPR indicator.

## Description

The Exp\_i-SpectrAnalysis\_WPR Expert Advisor is based on change of direction of the [i-SpectrAnalysis\_WPR](/en/code/13757) indicator. The signal is formed when a bar is closing if there is change in color of the indicator line.

This Expert Advisor requires the compiled indicator file i-SpectrAnalysis\_WPR.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

It should be noted, that the averaging algorithm used in the i-SpectrAnalysis\_WPR causes the resulting indicator to be redrawn on all bars. Therefore, after some it is impossible to get the picture of the real indicator state for the moment when the deal was performed.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. The instances of history of deals on the chart.](https://c.mql5.com/18/277/iTesterGraph__1.png "Fig.1. The instances of history of deals on the chart.")

Fig.1. The instances of history of deals on the chart.

Testing results for 2015 on AUDUSD H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/277/sTesterGraphReport__3.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
