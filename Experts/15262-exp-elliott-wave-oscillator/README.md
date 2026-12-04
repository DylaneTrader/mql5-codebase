# Exp_Elliott_Wave_Oscillator

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-06-30T12:33Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15262
- **Fichiers** : `Exp_Elliott_Wave_Oscillator.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `Elliott_Wave_Oscillator.mq5`

> Trading system based on Elliott_Wave_Oscillator indicator signals.

## Description

Trading system based on [Elliott\_Wave\_Oscillator](/en/code/15260) indicator signals. The signal is formed when a bar is closing if there is a change in histogram direction.

The Expert Advisor uses the compiled indicator file Elliott\_Wave\_Oscillator.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/276/pTesterGraph__3.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 at EURUSD H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/276/jTesterGraphReport__5.png "Fig. 2. Charts of testing results")

Fig. 2. Charts of testing results
