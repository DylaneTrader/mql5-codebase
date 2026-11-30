# Exp_i-KlPrice_Vol

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T12:55Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22869
- **Fichiers** : `Exp_i-KlPrice_Vol.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `i-KlPrice_Vol.mq5`

> A trading system based on the signals of indicator i-KlPrice_Vol

## Description

Trading system based on [i-KlPrice\_Vol](/en/code/22688) indicator signals. The signal is formed when a bar is closing if there is breakthrough of an overbought/oversold level. Since there are two levels, each of the levels has its own position with its own magic number and size for a breakthrough:

```
input uint Magic1=555;            //Magic number for orders by a normal signal
input uint Magic2=777;            //Magic number for orders by a strong signal
input double MM1=0.1;             //Share of a deposit in a deal (normal signal)
input double MM2=0.2;             //Share of a deposit in a deal (strong signal)
```

This Expert Advisor requires the compiled **i-KlPrice\_Vol.ex5** indicator file in order to run. Place it to **<terminal\_data\_folder>\MQL5\Indicators**.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Sample deals on the chart](https://c.mql5.com/18/289/dTesterGraph__1.png "Fig. 1. Sample deals on the chart")

Fig. 1. Sample deals on the chart

Testing results for 2017 at EURUSD H6:

![Fig. 2. Testing results chart](https://c.mql5.com/18/289/bTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
