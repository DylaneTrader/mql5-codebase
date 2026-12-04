# Exp_XDPOCandle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-06-30T12:50Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15513
- **Fichiers** : `Exp_XDPOCandle.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `XDPO.mq5`, `XDPOCandle.mq5`

> Trading system based on XDPOCandle indicator signals.

## Description

Trading system based on [XDPOCandle](/en/code/15481) indicator signals. A signal to perform a deal is formed at the close of a bar if the color of the indicator candlesticks changes from orange to light green or vice versa.

Place XDPOCandle.ex5 and XDPO.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/276/nTesterGraph__5.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 at EURUSD H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/276/vTesterGraphReport__1.png "Fig. 2. Charts of testing results")

Fig. 2. Charts of testing results
