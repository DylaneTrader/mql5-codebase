# Exp_ColorPEMA_Digit_Tm_Plus

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-02-07T08:50Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23441
- **Fichiers** : `Exp_ColorPEMA_Digit_Tm_Plus.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorPEMA_Digit.mq5`

> A trading system based on the signals of indicator ColorPEMA_Digit with the possibility to set a fixed position holding time

## Description

A trading system based on the signals of indicator [ColorPEMA\_Digit](/en/code/23426 "ColorJFatl_Digit - indicator for MetaTrader 5") with the possibility to set a fixed position holding time The signal is formed when a bar is closing if there is change in color of the indicator. Once position holding time exceeds a preset fixed limit, the position is immediately closed:

```
input bool   TimeTrade=true;      //Enabling position exit by time
input uint   nTime=240;           //Open position holding time in minutes
```

For the generated EA to operate correctly, the compiled **ColorPEMA\_Digit.ex5** indicator file should be in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Sample deals on the chart](https://c.mql5.com/18/290/oTesterGraph__1.png "Fig. 1. Sample deals on the chart")

Fig. 1. Sample deals on the chart

Testing results on EURUSD H4 over the year 2017:

![Fig. 2. Testing results chart](https://c.mql5.com/18/290/sTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
