# Exp_ColorBullsGap

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-02-08T16:37Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14434
- **Fichiers** : `exp_colorbullsgap.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorbulls.mq5`, `colorbullsgap.mq5`

> The Exp_ColorBullsGap Expert Advisor based on signals of the ColorBullsGap indicator.

## Description

The Exp\_ColorBullsGap Expert Advisor based on signals of the [ColorBullsGap](/en/code/14318) indicator. The signal is formed when a bar is closing if there is change in histogram color of the indicator.

Place ColorBulls.ex5 and ColorBullsGap.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/275/bTesterGraph__2.png "Fig. 1. Trade examples on the chart")

Fig. 1. Trade examples on the chart

Testing results for 2014 at GBPJPY H12:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/275/fTesterGraphReport__2.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
