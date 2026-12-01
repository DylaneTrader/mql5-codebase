# Exp_TrendManager_Tm_Plus

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T15:50Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21998
- **Fichiers** : `Exp_TrendManager_Tm_Plus.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `TrendManager.mq5`

> The trading system based on TrendManager indicator signals with the possibility to set a fixed position holding time

## Description

The trading system based on [TrendManager](/en/code/21768 "ColorJFatl_Digit - indicator for MetaTrader 5") indicator signals with the possibility to set a fixed position holding time. The trade signal is formed when a bar is closing if the color of the indicator bar has changed or it has appeared after an absence. Once position holding time exceeds a preset fixed limit, the position will be closed immediately:

```
input bool   TimeTrade=true;      //Enabling position exit by time
input uint   nTime=12000;         //Open position holding time in minutes
```

For the generated EA to operate correctly, the compiled **TrendManager.ex5** indicator file should be available in the <terminal\_data\_directory>\MQL5\Indicators folder.

Note that library file **TradeAlgorithms.mqh** is designed for using EAs with the brokers that offer a **nonzero spread** and a possibility to set Stop Loss and Take Profit **simultaneously with opening** a position. You can download the other versions of this library at [Trade Algorithms](/en/code/1578 "TradeAlgorithms - library for MetaTrader 5").

Default Expert Advisor's input parameters with stops have been used during tests shown below.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/287/sTesterGraph__3.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for GBPJPY H4 over the year 2017:

![Fig. 2. Test results chart](https://c.mql5.com/18/287/nTesterGraphReport__3.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
