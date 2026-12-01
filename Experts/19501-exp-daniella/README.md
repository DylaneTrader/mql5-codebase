# Exp_Daniella

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-01-22T09:55Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19501
- **Fichiers** : `Exp_Daniella.mq5`, `TradeAlgorithms.mqh`, `Daniella.mq5`

> A trading system based on the signals of the Daniella semaphore signal indicator.

## Description

Trading system based on [Daniella](/en/code/19426 "Daniella - indicator for MetaTrader 5") indicator signals. A signal is generated at the close of a bar if a colored indicator arrow has appeared.

The Expert Advisor uses the compiled indicator file Daniella.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default input parameters of the Expert Advisor were used during the tests shown below. Stop Loss and Take Profit were not used during testing.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/282/jTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart.

Results of backtests for 2016 on GBPJPY H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/282/gTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart.
