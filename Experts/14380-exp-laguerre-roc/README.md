# Exp_Laguerre_ROC

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-01-20T10:15Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14380
- **Fichiers** : `exp_laguerre_roc.mq5`, `tradealgorithms.mqh`, `laguerre_roc.mq5`

> Trading system based on the signals of the Laguerre_ROC indicator.

## Description

Trading system based on the signals of the [Laguerre\_ROC](/en/code/2106) indicator. The position opening signal is formed when a bar is closing if there is breakthrough of the histogram in overbought/oversold level. The positions are closed during the zero line breakout.

This Expert Advisor requires the compiled indicator file Laguerre\_ROC.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/274/9TesterGraph__5.png "Fig. 1. Trade examples on the chart")

Fig. 1. Trade examples on the chart

Testing results for 2014 on USDJPY H8:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/274/bTesterGraphReport__2.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
