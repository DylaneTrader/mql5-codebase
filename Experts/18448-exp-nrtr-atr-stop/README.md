# Exp_NRTR_ATR_STOP

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-08-10T10:53Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18448
- **Fichiers** : `Exp_NRTR_ATR_STOP.mq5`, `TradeAlgorithms.mqh`, `NRTR_ATR_STOP.mq5`

> The trading system is based on the NRTR_ATR_STOP indicator signals.

## Description

The trading system is based on the [NRTR\_ATR\_STOP](/en/code/7038 "NRTR_ATR_STOP - indicator for MetaTrader 5") indicator signals. A signal is formed at the close of a bar, if a large colored star has appeared.

The Expert Advisor uses the compiled indicator file NRTR\_ATR\_STOP.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default input parameters of the Expert Advisor were used during the tests shown below. Stop Loss and Take Profit were not used during testing.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/193/qTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 at GBPUSD H1:

![Fig. 2. Testing results chart](https://c.mql5.com/18/193/1TesterGraphReport__3.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
