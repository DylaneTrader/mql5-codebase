# Exp_AnchoredMomentumCandle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-01-20T10:23Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14392
- **Fichiers** : `exp_anchoredmomentumcandle.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `anchoredmomentum.mq5`, `anchoredmomentumcandle.mq5`

> The Exp_AnchoredMomentumCandle Expert Advisor based on signals of the AnchoredMomentumCandle indicator.

## Description

The Exp\_AnchoredMomentumCandle Expert Advisor based on signals of the [AnchoredMomentumCandle](/en/code/13094) indicator. The signal is formed when a bar is closing if there is change in candlestick color of the indicator.

Place AnchoredMomentum.ex5 and AnchoredMomentumCandle.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/192/cTesterGraph__1.png "Fig. 1. Trade examples on the chart")

Fig. 1. Trade examples on the chart

Testing results for 2014 at USDJPY H12:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/192/gTesterGraphReport__2.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
