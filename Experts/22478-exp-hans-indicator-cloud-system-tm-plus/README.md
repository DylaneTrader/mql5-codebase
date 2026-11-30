# Exp_Hans_Indicator_Cloud_System_Tm_Plus

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-18T19:18Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22478
- **Fichiers** : `Exp_Hans_Indicator_Cloud_System_Tm_Plus.mq5`, `TradeAlgorithms.mqh`, `Hans_Indicator_Cloud_System.mq5`

> The trading system based on Hans_Indicator_Cloud_System indicator signals with the possibility to set a fixed position holding time

## Description

The trading system based on [Hans\_Indicator\_Cloud\_System](/en/code/22455/202455#!tab=code "Rj_SlidingRangeRj_Digit_System - indicator for MetaTrader 5") indicator signals with the possibility to set a fixed position holding time. The signal is formed when a bar is closing if there is a channel breakthrough. Once position holding time exceeds a preset fixed limit, the position will be closed immediately:

```
input bool   TimeTrade=true;      //Enabling position exit by time
input uint   nTime=1500;          //Open position holding time in minutes
```

For the generated EA to operate correctly, the compiled **Hans\_Indicator\_Cloud\_System.ex5** indicator file should be available in the <terminal\_data\_directory>\MQL5\Indicators folder. The trading system is a further development of the [Exp\_Hans\_Indicator\_Cloud\_System](/en/code/22477) EA code by adding the ability to hold positions for a fixed time.

The EA works on timeframes not higher than M30:

```
input ENUM_TIMEFRAMES InpInd_Timeframe=PERIOD_M30;//Hans_Indicator_Cloud_System indicator timeframe
```

Default Expert Advisor's input parameters have been used during tests shown below. No stop loss and take profit were used.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/288/1TesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2017 on EURJPY M30:

![Fig. 2. Test results chart](https://c.mql5.com/18/288/yTesterGraphReport__1.png "Fig. 2. Test results chart")  

Fig. 2. Test results chart
