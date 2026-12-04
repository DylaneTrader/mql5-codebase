# Exp_BlauCMI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-12-18T10:47Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1933
- **Fichiers** : `exp_blaucmi.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `blaucmi.mq5`

> A trading system that uses the Candle Momentum Index.

## Description

A trading system that uses the [Candle Momentum Index](/en/code/1922) oscillator. A decision about a deal is made when the oscillator changes direction of its movement.

Place the compiled file of the indicator BlauCMI.ex5 to the terminal\_data\_folder\MQL5\Indicators.

It should be considered that the TradeAlgorithms.mqh library file is designed to use Expert Advisors by brokers who offer **nonzero spread** and ability to set Stop Loss and Take Profit **simultaneously opening** a position. Other variants of this library can be downloaded from [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/260/Blau_Candle_Momentum_Index_MQL5_Trade_Signals__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2012 at EURUSD H1:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/260/Blau_Candle_Momentum_Index_MQL5_Test_Results__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
