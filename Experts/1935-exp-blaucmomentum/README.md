# Exp_BlauCMomentum

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-12-18T10:50Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1935
- **Fichiers** : `exp_blaucmomentum.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `blaucmomentum.mq5`

> A trading system that uses the Candle Momentum indicator.

## Description

A trading system that uses the [Candle Momentum](/en/code/1924) indicator.

A trade decision is made when the momentum changes direction or at the breakthrough of the zero line. The following input parameter is used for selecting an entry algorithm option:

```
input AlgMode Mode=twist;      //the algorithm to enter the market
```

For a correct operation of the EA, place the compiled indicator file BlauCMomentum.ex5 to the terminal\_data\_folder\MQL5\Indicators.

It should be considered that the TradeAlgorithms.mqh library file is designed to use Expert Advisors by brokers who offer **nonzero spread** and ability to set Stop Loss and Take Profit **simultaneously opening** a position. Other variants of this library can be downloaded from [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/260/Blau_Candle_Momentum_Oscillator_MQL5_Trade_Signals__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2012-2013 at EURUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/260/Blau_Candle_Momentum_Oscillator_MQL5_Test_Results__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
