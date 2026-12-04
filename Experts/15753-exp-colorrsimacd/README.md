# Exp_ColorRsiMACD

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-07-20T14:33Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15753
- **Fichiers** : `Exp_ColorRsiMACD.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorRsiMACD.mq5`

> The Exp_ColorRsiMACD Expert Advisor based on the signals taken from the ColorRsiMACD histogram.

## Description

The Exp\_ColorRsiMACD Expert Advisor based on the signals taken from the [ColorRsiMACD](/en/code/15751) histogram. The signal is formed when a bar is closing if there is breakout of the zero level by the MACD histogram or if there is change in the direction of the histogram or signal line and also if there is breakout of the signal line by the histogram (depending on the options selected in the Mode input parameter).

```
input AlgMode Mode=MACDdisposition;//algorithm to enter the market
```

This Expert Advisor requires the compiled indicator file ColorRsiMACD.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/277/pTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2015 at USDJPY H6:

![Fig. 2. Testing results chart](https://c.mql5.com/18/277/lTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
