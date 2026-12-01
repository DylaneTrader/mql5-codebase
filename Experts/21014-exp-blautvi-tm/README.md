# Exp_BlauTVI_Tm

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-07-09T11:10Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21014
- **Fichiers** : `Exp_BlauTVI_Tm.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `BlauTVI.mq5`

> Expert Advisor Exp_BlauTVI_Tm based on the signals of trend-following indicator BlauTVI

## Description

Expert Advisor Exp\_BlauTVI\_Tm is based on the signals of trend-following indicator [BlauTVI](/en/code/11437 "BlauTVI - an indicator for MetaTrader 5"), with the option of setting a strict trading time interval. The signal is formed when a bar is closing if the indicator histogram changes direction.

It is possible to specify trading time in input parameters to trade in the specified time interval:

```
input bool   TimeTrade=true;      //Allow trading in the specified interval
input HOURS  StartH=ENUM_HOUR_0;  //Trading start (hours)
input MINUTS StartM=ENUM_MINUT_0; //Trading start (Minutes)
input HOURS  EndH=ENUM_HOUR_23;   //Trading end (hours)
input MINUTS EndM=ENUM_MINUT_59;  //Trading end (minutes) 
```

Two variables (hours and minutes) are provided for the operation start time, and two similar variables for the end time.

Default settings enable the Expert Advisor to trade the whole trading session from 0:00, while all positions are closed at 23:59.

If the start time is later than the specified end time, the Expert Advisor will close positions the next day, at the specified time.

For the EA to be compiled correctly, the compiled file of indicator  **BlauTVI.ex5** must be in the terminal\_data\_directory\MQL5\Indicators folder. Upon compiling the EA, the indicator is in the EA's code as a resource, so its presence in the relevant terminal folder is not necessary.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download other versions of this library at [TradeAlgorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig 1. Examples of deals on the chart](https://c.mql5.com/18/285/hTesterGraph__1.png "Fig 1. Examples of deals on the chart")

Fig 1. Examples of deals on the chart

Testing results for 2016 at USDJPY H1:

![Fig. 2. Testing results chart](https://c.mql5.com/18/285/eTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
