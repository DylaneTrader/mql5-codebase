# Exp_XKRI_Histogram

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-11-03T07:44Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13962
- **Fichiers** : `exp_xkri_histogram.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `xkri_histogram.mq5`

> The Exp_XKRI_Histogram Expert Advisor is based on the XKRI_Histogram oscillator change of direction.

## Description

The Exp\_XKRI\_Histogram Expert Advisor is based on the [XKRI\_Histogram](/en/code/13957) oscillator change of direction. The signal is formed when a bar is closing if there is change of direction of the indicator.

This Expert Advisor requires the compiled indicator file XKRI\_Histogram.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/274/yTesterGraph__1.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 on GBPJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/274/aTesterGraphReport_en__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
