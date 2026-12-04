# Exp_BinaryWave_StDev

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-06-30T12:40Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15327
- **Fichiers** : `exp_binarywave_stdev.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `BinaryWave_StDev.mq5`

> Trading system based on BinaryWave_StDev indicator signals.

## Description

Trading system based on [BinaryWave\_StDev](/en/code/12970) indicator signals. A signal is formed at the close of a bar if a color point of the indicator has appeared. Market exit signal is generated if the indicator change direction is opposite to an open position.

The Expert Advisor uses the compiled indicator file BinaryWave\_StDev.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/276/sTesterGraph__5.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 at EURUSD H8:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/276/lTesterGraphReport__3.png "Fig. 2. Charts of testing results")

Fig. 2. Charts of testing results
