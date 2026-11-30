# Exp_XWPR_Histogram_Vol

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-18T19:18Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22480
- **Fichiers** : `Exp_XWPR_Histogram_Vol.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `XWPR_Histogram_Vol.mq5`

> Trading system based on XWPR_Histogram_Vol indicator signals

## Description

The trading system based on the signals of the [XWPR\_Histogram\_Vol](/en/code/22427/202370#!tab=code) indicator. The signal is formed when a bar is closing if there is breakthrough of an overbought/oversold level. Since there are two levels, each of the levels has its own position with its own magic number and size for a breakthrough:

```
input uint Magic1=555;            //Magic number for normal signal orders
input uint Magic2=777;            //Magic number for strong signal orders
input double MM1=0.1;             //Share of financial resources from the deposit in a trade (normal signal)
input double MM2=0.2;             //Share of financial resources from the deposit in a trade (strong signal)
```

For the generated EA to operate correctly, the compiled **XWPR\_Histogram\_Vol.ex5** indicator file should be available in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/288/eTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2017 on EURJPY H4:

![Fig. 2. Test results chart](https://c.mql5.com/18/288/cTesterGraphReport__1.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
