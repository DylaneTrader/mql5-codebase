# Exp_Volume_Weighted_MACandle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-10-10T14:43Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15899
- **Fichiers** : `Exp_Volume_Weighted_MACandle.mq5`, `TradeAlgorithms.mqh`, `Volume_Weighted_MA.mq5`, `Volume_Weighted_MACandle.mq5`

> Trading system based on Volume_Weighted_MACandle indicator signals.

## Description

Trading system based on [Volume\_Weighted\_MACandle](/en/code/15875) indicator signals. A signal to perform a deal is formed at the close of a bar if the color of the indicator candlesticks changes from green to pink or vice versa.

Place Volume\_Weighted\_MACandle.ex5 and Volume\_Weighted\_MA.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/277/wTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2015 at GBPUSD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/277/iTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
