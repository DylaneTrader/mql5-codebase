# Exp_ColorJJRSX_Tm_Plus

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-03-01T11:11Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19666
- **Fichiers** : `Exp_ColorJJRSX_Tm_Plus.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorJJRSX.mq5`

> A trading system based on ColorJJRSX indicator signals with the possibility to set a fixed position holding time.

## Description

A trading system based on [ColorJJRSX](/en/code/1594 "ColorJJRSX - indicator for MetaTrader 5") indicator signals with the possibility to set a fixed position holding time. A signal is formed at the close of a bar, if the direction of the indicator movement (the indicator color) has changed. Once position holding time exceeds a preset fixed limit, the position is immediately closed:

```
input bool   TimeTrade=true;      //Enabling position exit by time
input uint   nTime=240;           //Open position holding time in minutes
```

This Expert Advisor uses the compiled indicator file **ColorJJRSX.ex5** for operation. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the **TradeAlgorithms.mqh** library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default input parameters of the Expert Advisor were used during the tests shown below. Stop Loss and Take Profit were not used during testing.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/282/1TesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2016 at AUDUSD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/282/tTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
