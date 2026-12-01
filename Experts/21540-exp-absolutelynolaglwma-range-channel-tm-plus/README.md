# Exp_AbsolutelyNoLagLwma_Range_Channel_Tm_Plus

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-08-23T13:34Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21540
- **Fichiers** : `Exp_AbsolutelyNoLagLwma_Range_Channel_Tm_Plus.mq5`, `TradeAlgorithms.mqh`, `AbsolutelyNoLagLwma_Range_Channel.mq5`

> The trading system based on AbsolutelyNoLagLwma_Range_Channel indicator signals with the possibility to set a fixed position holding time.

## Description

The trading system based on [AbsolutelyNoLagLwma\_Range\_Channel](/en/code/21308 "AbsolutelyNoLagLwma_Range_Channel - indicator for MetaTrader 5") indicator signals with the possibility to set a fixed position holding time. The signal is formed when a bar is closing if there is a channel breakthrough. Once position holding time exceeds a preset fixed limit, the position will be closed immediately:

```
input bool   TimeTrade=true;      //Enabling position exit by time
input uint   nTime=480;           //Open position holding time in minutes
```

This Expert Advisor uses the compiled indicator file **AbsolutelyNoLagLwma\_Range\_Channel.ex5** for operation. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during tests shown below.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/286/sTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2017 on EURJPY H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/286/cTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
