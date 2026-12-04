# Exp_NRTR_extr

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-06-30T12:29Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15248
- **Fichiers** : `Exp_NRTR_extr.mq5`, `TradeAlgorithms.mqh`, `NRTR_extr.mq5`

> Trading system based on NRTR_extr indicator signals.

## Description

Trading system based on [NRTR\_extr](/en/code/15244) indicator signals. A signal is formed at the close of a bar if a large colored dot of the indicator has appeared.

The Expert Advisor uses the compiled indicator file NRTR\_extr.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/276/3TesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 at GBPUSD H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/276/yTesterGraphReport__1.png "Fig. 2. Charts of testing results")

Fig. 2. Charts of testing results
