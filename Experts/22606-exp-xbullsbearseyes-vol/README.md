# Exp_XBullsBearsEyes_Vol

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-18T19:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22606
- **Fichiers** : `Exp_XBullsBearsEyes_Vol.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `XBullsBearsEyes_Vol.mq5`

> The trading system based on XBullsBearsEyes_Vol indicator signals

## Description

The trading system based on the signals of the [XBullsBearsEyes\_Vol](/en/code/22570/203785#!tab=code) indicator. The signal is formed when a bar is closing if there is breakthrough of an overbought/oversold level. Since there are two levels, each of the levels has its own position with its own magic number and size for a breakthrough:

```
input uint Magic1=555;            //Magic number for normal signal orders
input uint Magic2=777;            //Magic number for strong signal orders
input double MM1=0.1;             //Share of financial resources from the deposit in a trade (normal signal)
input double MM2=0.2;             //Share of financial resources from the deposit in a trade (strong signal)
```

For the generated EA to operate correctly, the compiled **XBullsBearsEyes\_Vol.ex5** indicator file should be available in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/289/6TesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2017 at EURUSD H8:

![Fig. 2. Test results chart](https://c.mql5.com/18/289/nTesterGraphReport__1.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
