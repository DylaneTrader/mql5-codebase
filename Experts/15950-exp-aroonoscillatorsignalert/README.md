# Exp_AroonOscillatorSignAlert

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-10-10T14:56Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15950
- **Fichiers** : `Exp_AroonOscillatorSignAlert.mq5`, `TradeAlgorithms.mqh`, `AroonOscillator.mq5`, `AroonOscillatorSignAlert.mq5`

> Trading system based on AroonOscillatorSignAlert indicator signals.

## Description

Trading system based on [AroonOscillatorSignAlert](/en/code/15942) indicator signals. A signal is formed at the close of a bar if a color icon of the indicator has appeared.

Place AroonOscillator.ex5 and AroonOscillatorSignAlert.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/277/qTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2015 at EURAUD H8:

![Fig. 2. Testing results chart](https://c.mql5.com/18/277/qTesterGraphReport__3.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
