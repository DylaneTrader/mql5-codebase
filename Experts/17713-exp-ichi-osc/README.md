# Exp_ICHI_OSC

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-03-22T16:22Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17713
- **Fichiers** : `Exp_ICHI_OSC.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ICHI_OSC.mq5`

> Trading system based on the signals of the ICHI_OSC indicator

## Description

Trading system based on the signals of the [ICHI\_OSC](/en/code/17643 "ICHI_OSC - indicator for MetaTrader 5") indicator. A signal is formed at the close of a bar, if the direction of the indicator histogram has changed.

The Expert Advisor uses the compiled indicator file "ICHI\_OSC.ex5" for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/280/4TesterGraph__3.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 on GBPJPY H8:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/280/0TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
