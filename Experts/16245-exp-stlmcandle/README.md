# Exp_STLMCandle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-09-19T12:56Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16245
- **Fichiers** : `Exp_STLMCandle.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorSTLM_HISTOGRAM.mq5`, `STLMCandle.mq5`

> Trading system based on STLMCandle indicator signals.

## Description

Trading system based on [STLMCandle](/en/code/16142) indicator signals. A signal to perform a deal is formed at the close of a bar if the color of the indicator candlesticks changes from blue-green to orange or vice versa.

Place STLMCandle.ex5 and ColorSTLM\_HISTOGRAM.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/278/4TesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2015 at EURUSD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/278/3TesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
