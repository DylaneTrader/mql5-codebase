# Exp_ColorJFatl_Digit_Tm

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-08-10T10:30Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18424
- **Fichiers** : `Exp_ColorJFatl_Digit_Tm.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorJFatl_Digit.mq5`

> The Exp_ColorJFatl_Digit_Tm Expert Advisor is based on the ColorJFatl_Digit indicator signals and provides the possibility to set a strict trading time interval.

## Description

The Exp\_ColorJFatl\_Digit\_Tm Expert Advisor is based on the [ColorJFatl\_Digit](/en/code/15735 "ColorJFatl_Digit - indicator for MetaTrader 5") indicator signals and provides the possibility to set a strict trading time interval.

A trade signal is formed when a bar is closing, if the indicator color has changed.

It is possible to specify trading time in input parameters to trade in the specified time interval:

```
input bool   TimeTrade=true;      //Allow trading in the specified interval
input HOURS  StartH=ENUM_HOUR_0;  //Trading start (hours)
input MINUTS StartM=ENUM_MINUT_0; //Trading start (minutes)
input HOURS  EndH=ENUM_HOUR_23;   //Trading end (hours)
input MINUTS EndM=ENUM_MINUT_59;  //Trading end (minutes) 
```

Two variables (hours and minutes) are provided for the operation start time, and two similar variable for the end time.

Default settings enable the Expert Advisor to trade the whole trading session from 0:00, while all positions are closed at 23:59.

If the start time is later than the specified end time, the Expert Advisor will close positions the next day, at the specified time.

For a correct operation of the Expert Advisor, you should save the ColorJFatl\_Digit.ex5 compiled indicator file to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default input parameters of the Expert Advisor were used during the tests shown below. Stop Loss and Take Profit were not used during testing.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/281/oTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 at EURUSD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/281/TesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
