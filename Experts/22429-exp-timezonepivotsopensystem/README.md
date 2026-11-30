# Exp_TimeZonePivotsOpenSystem

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-18T19:21Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22429
- **Fichiers** : `Exp_TimeZonePivotsOpenSystem.mq5`, `TradeAlgorithms.mqh`, `TimeZonePivotsOpenSystem.mq5`

> The trading system based on the signals of the TimeZonePivotsOpenSystem indicator

## Description

The trading system based on the signals of the [TimeZonePivotsOpenSystem](/en/code/22407/202302#!tab=code "Rj_SlidingRangeRj_Digit_System - indicator for MetaTrader 5") indicator. The signal is formed when a bar is closing if there is a channel breakthrough.

For the generated EA to operate correctly, the compiled **TimeZonePivotsOpenSystem.ex5** indicator file should be available in the <terminal\_data\_directory>\MQL5\Indicators folder.

The EA works on timeframes not higher than H1:

```
input ENUM_TIMEFRAMES InpInd_Timeframe=PERIOD_H1; // TimeZonePivotsOpenSystem indicator timeframe
```

Default Expert Advisor's input parameters have been used during tests shown below.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/288/qTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Test results for 2017 at EURUSD H1:

![Fig. 2. Test results chart](https://c.mql5.com/18/288/pTesterGraphReport__1.png "Fig. 2. Test results chart")  

Fig. 2. Test results chart
