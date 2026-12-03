# Exp_Stopreversal

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-11-03T12:27Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18942
- **Fichiers** : `Exp_Stopreversal.mq5`, `TradeAlgorithms.mqh`, `Stopreversal.mq5`

> A trading system based on the Stopreversal indicator signals.

## Description

A trading system based on the [Stopreversal](/en/code/18922 "Stopreversal - indicator for MetaTrader 5") indicator signals. A signal is generated at the close of a bar if a colored indicator arrow has appeared.

The Expert Advisor uses the compiled indicator file Stopreversal.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default input parameters of the Expert Advisor were used during the tests shown below. Stop Loss and Take Profit were not used during testing.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/281/gTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 at EURUSD H6:

![Fig. 2. Testing results chart](https://c.mql5.com/18/281/aTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
