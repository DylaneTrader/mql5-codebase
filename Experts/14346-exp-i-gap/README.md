# Exp_i-GAP

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-01-20T10:03Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14346
- **Fichiers** : `exp_i-gap.mq5`, `tradealgorithms.mqh`, `i-gap.mq5`

> Trading system based on the signals of the i-GAP indicator.

## Description

Trading system based on the signals of the [i-GAP](/en/code/1914) indicator. The signal is formed when a bar is closing if there has been an emergence of the up or down arrow.

This Expert Advisor requires the compiled indicator file i-GAP.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/274/2TesterGraph__1.png "Fig. 1. Trade examples on the chart")

Fig. 1. Trade examples on the chart

Testing results for 2014 at EURUSD H2:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/274/8TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
