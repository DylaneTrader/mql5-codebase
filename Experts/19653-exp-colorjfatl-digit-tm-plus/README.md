# Exp_ColorJFatl_Digit_Tm_Plus

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-03-01T10:56Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19653
- **Fichiers** : `Exp_ColorJFatl_Digit_Tm_Plus.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorJFatl_Digit.mq5`

> A trading system based on ColorJFatl_Digit indicator signals with the possibility to set a fixed position holding time.

## Description

A trading system based on [ColorJFatl\_Digit](/en/code/15735 "ColorJFatl_Digit - indicator for MetaTrader 5") indicator signals with the possibility to set a fixed position holding time. A signal is formed at a bar closing moment, if the indicator color has changed. Once position holding time exceeds a preset fixed limit, the position is immediately closed:

```
input bool   TimeTrade=true;      //Enabling position exit by time
input uint   nTime=240;           //Open position holding time in minutes
```

This Expert Advisor uses the compiled indicator file **ColorJFatl\_Digit.ex5** for operation. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the **TradeAlgorithms.mqh** library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default input parameters of the Expert Advisor were used during the tests shown below. Stop Loss and Take Profit were not used during testing.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/282/eTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2016 at GBPUSD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/282/kTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
