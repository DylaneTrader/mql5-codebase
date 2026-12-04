# Exp_iCCI_NR

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-01-20T10:50Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14475
- **Fichiers** : `exp_icci_nr.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `icci_nr.mq5`

> Trading system using the iCCI_NR indicator.

## Description

Trading system using the [iCCI\_NR](/en/code/14466) indicator. The position opening signal is formed at the bar closing time if there is a breakout of the support and resistance levels with a change in color. The position closing signals are formed if there is a breakout of the mean line of the indicator.

The Expert Advisor requires the compiled indicator file iCCI\_NR.ex5 . Place it to terminal\_data\_directory\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/275/kTesterGraph__1.png "Fig. 1. Trade examples on the chart")

Fig. 1. Trade examples on the chart

Testing results for 2014 at GBPJPY H8:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/275/bTesterGraphReport__3.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
