# Exp_CenterOfGravityCandle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:57Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16786
- **Fichiers** : `exp_centerofgravitycandle.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `CenterOfGravityCandle.mq5`

> The Exp_CenterOfGravityCandles Expert Advisor is based on signals of the CenterOfGravityCandles indicator.

## Description

The Exp\_CenterOfGravityCandles Expert Advisor is based on signals of the [CenterOfGravityCandles](/en/code/16734) indicator. The signal is formed when a bar is closing if there is change in candlestick color of the indicator.

This Expert Advisor requires the compiled indicator file CenterOfGravityCandles.ex5 in order to run. Place it to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/193/lTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 at EURUSD H6:

![Fig. 2. Testing results chart](https://c.mql5.com/18/193/1TesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
