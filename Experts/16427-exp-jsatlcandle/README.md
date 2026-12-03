# Exp_JSatlCandle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-18T09:34Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16427
- **Fichiers** : `Exp_JSatlCandle.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `JSatl.mq5`, `JSatlCandle.mq5`

> The Exp_JSatlCandle Expert Advisor based on signals of the JSatlCandle indicator.

## Description

The Exp\_JSatlCandle Expert Advisor based on signals of the [JSatlCandle](/en/code/16417) indicator. The signal is formed when a bar is closing if there is change in candlestick color of the indicator.

Place JSatl.ex5 and JSatlCandle.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/278/mTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 at EURUSD H6:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/278/rTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
