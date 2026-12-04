# Exp_LeManTrendHist

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-02-08T16:33Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14375
- **Fichiers** : `exp_lemantrendhist.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `lemantrendhist.mq5`

> Trading system based on the signals of the LeManTrendHist indicator.

## Description

Trading system based on the signals of the [LeManTrendHist](/en/code/14373) indicator. The signal is formed when a bar is closing if there is change in histogram direction.

This Expert Advisor requires the compiled indicator file LeManTrendHist.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/274/zTesterGraph__3.png "Fig. 1. Trade examples on the chart")

Fig. 1. Trade examples on the chart

Testing results for 2014 on USDJPY H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/274/2TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
