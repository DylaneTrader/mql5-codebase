# Exp_ColorFisher_m11

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-11-03T11:48Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18785
- **Fichiers** : `Exp_ColorFisher_m11.mq5`, `TradeAlgorithms.mqh`, `ColorFisher_m11.mq5`

> A trading system based on the ColorFisher_m11 indicator signals.

## Description

A trading system based on the signals of the [ColorFisher\_m11](/en/code/18771 "ColorFisher_m11 - indicator for MetaTrader 5") indicator. A signal to open a position is generated at the close of a bar if the color of the histogram has changed to blue or pink, i.e. when the oscillator has entered the overbought or oversold zone. The position closing signal is formed when the histogram color changes to opposite.

This Expert Advisor requires the compiled indicator file ColorFisher\_m11.ex5 in order to run. Add it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default input parameters of the Expert Advisor were used during the tests shown below. Stop Loss and Take Profit were not used during testing.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/281/oTesterGraph__3.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 at GBPUSD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/281/xTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
