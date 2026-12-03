# Exp_i-CAi_StDev

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-10-10T15:32Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16015
- **Fichiers** : `Exp_i-CAi_StDev.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `i-CAi_StDev.mq5`

> Trading system based on the signals of the i-CAi_StDev indicator.

## Description

Trading system based on the signals of the [i-CAi\_StDev](/en/code/15989) indicator. A signal is formed at the close of a bar if a color point of the indicator has appeared. Market exit signal is generated if the indicator change direction is opposite to an open position.

This Expert Advisor requires the compiled indicator file i-CAi\_StDev.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/277/9TesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2015 at EURUSD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/277/nTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
