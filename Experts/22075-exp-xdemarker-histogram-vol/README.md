# Exp_XDeMarker_Histogram_Vol

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T15:34Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22075
- **Fichiers** : `Exp_XDeMarker_Histogram_Vol.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `XDeMarker_Histogram_Vol.mq5`

> The trading system based on XDeMarker_Histogram_Vol indicator signals

## Description

The trading system based on the signals of the [XDeMarker\_Histogram\_Vol](/en/code/22002) indicator. The signal is formed when a bar is closing if there is breakthrough of an overbought/oversold level. Since there are two levels, each of the levels has its own position with its own magic number and size for a breakthrough:

```
input uint Magic1=555;            //Magic number for orders by a normal signal
input uint Magic2=777;            //Magic number for orders by a strong signal
input double MM1=0.1;             //Share of a deposit in a deal (normal signal)
input double MM2=0.2;             //Share of a deposit in a deal (strong signal)
```

For the generated EA to operate correctly, the compiled **XDeMarker\_Histogram\_Vol.ex5** indicator file should be available under the **<terminal\_data\_directory>\MQL5\Indicators**.

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/287/hTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2017 on USDCHF H2:

![Fig. 2. Test results chart](https://c.mql5.com/18/287/lTesterGraphReport__1.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
