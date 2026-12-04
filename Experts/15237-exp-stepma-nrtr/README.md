# Exp_StepMA_NRTR

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-06-30T12:25Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15237
- **Fichiers** : `exp_stepma_nrtr.mq5`, `TradeAlgorithms.mqh`, `StepMA_NRTR.mq5`

> Trading system based on StepMA_NRTR indicator signals.

## Description

Trading system based on [StepMA\_NRTR](/en/code/559) indicator signals. A signal is formed at the close of a bar if a color point of the indicator has appeared.

The Expert Advisor uses the compiled indicator file StepMA\_NRTR.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/276/fTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 at EURUSD H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/276/xTesterGraphReport__3.png "Fig. 2. Charts of testing results")

Fig. 2. Charts of testing results
