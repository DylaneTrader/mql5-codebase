# Exp_SSL_NRTR_Tm_Plus

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T14:53Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22118
- **Fichiers** : `Exp_SSL_NRTR_Tm_Plus.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `SSL_NRTR.mq5`

> The trading system based on SSL_NRTR indicator signals with the possibility to set a fixed position holding time

## Description

The trading system based on [SSL\_NRTR](/en/code/22000 "CandleStop_System - indicator for MetaTrader 5") indicator signals with the possibility to set a fixed position holding time. The signal is formed when a bar is closing if the indicator changes its color from a non-trend to a trend one or from a trend one to an opposite trend one. Once position holding time exceeds a preset fixed limit, the position will be closed immediately:

```
input bool   TimeTrade=true;       //Enabling position exit by time
input uint   nTime=3840;           //Open position holding time in minutes
```

For the generated EA to operate correctly, the compiled **SSL\_NRTR.ex5** indicator file should be in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters have been used during tests shown below.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/287/dTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for GBPJPY H4 over the year 2017:

![Fig. 2. Test results chart](https://c.mql5.com/18/287/qTesterGraphReport__3.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
