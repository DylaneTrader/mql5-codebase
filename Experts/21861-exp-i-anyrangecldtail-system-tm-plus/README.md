# Exp_i-AnyRangeCldTail_System_Tm_Plus

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T16:18Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21861
- **Fichiers** : `Exp_i-AnyRangeCldTail_System_Tm_Plus.mq5`, `TradeAlgorithms.mqh`, `i-AnyRangeCldTail_System.mq5`

> The trading system based on i-AnyRangeCldTail_System indicator signals with the possibility to set a fixed position holding time

## Description

The trading system based on [i-AnyRangeCldTail\_System](/en/code/21791 "Rj_SlidingRangeRj_Digit_System - indicator for MetaTrader 5") indicator signals with the possibility to set a fixed position holding time. The signal is formed when a bar is closing if there is a channel breakthrough. Once position holding time exceeds a preset fixed limit, the position will be closed immediately:

```
input bool   TimeTrade=true;      //Enabling position exit by time
input uint   nTime=1500;          //Open position holding time in minutes
```

This Expert Advisor requires the compiled indicator file **i-AnyRangeCldTail\_System.ex5** in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

The EA works on timeframes not higher than M30:

```
input ENUM_TIMEFRAMES InpInd_Timeframe=PERIOD_M30;//i-AnyRangeCldTail_System indicator timeframe
```

Default Expert Advisor's input parameters have been used during tests shown below.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/287/sTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for USDJPY M30 over the year 2017:

![Fig. 2. Test results chart](https://c.mql5.com/18/287/1TesterGraphReport__2.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
