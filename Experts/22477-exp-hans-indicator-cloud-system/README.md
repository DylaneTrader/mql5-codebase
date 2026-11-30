# Exp_Hans_Indicator_Cloud_System

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-18T19:18Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22477
- **Fichiers** : `Exp_Hans_Indicator_Cloud_System.mq5`, `TradeAlgorithms.mqh`, `Hans_Indicator_Cloud_System.mq5`

> The trading system based on the signals of the Hans_Indicator_Cloud_System indicator

## Description

The trading system based on the signals of the [Hans\_Indicator\_Cloud\_System](/en/code/22455/202455#!tab=code "Rj_SlidingRangeRj_Digit_System - indicator for MetaTrader 5") indicator. The signal is formed when a bar is closing if there is a channel breakthrough.

For the generated EA to operate correctly, the compiled **Hans\_Indicator\_Cloud\_System.ex5** indicator file should be available in the <terminal\_data\_directory>\MQL5\Indicators folder.

The EA works on timeframes not higher than M30:

```
input ENUM_TIMEFRAMES InpInd_Timeframe=PERIOD_M30;//Hans_Indicator_Cloud_System indicator timeframe
```

Default Expert Advisor's input parameters have been used during tests shown below.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/288/rTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2017 on EURJPY M30:

![Fig. 2. Test results chart](https://c.mql5.com/18/288/sTesterGraphReport__1.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
