# Exp_ColorPEMA_Digit_Tm_Plus_MMRec_Duplex

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-02-07T08:51Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23442
- **Fichiers** : `Exp_ColorPEMA_Digit_Tm_Plus_MMRec_Duplex.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorPEMA_Digit.mq5`

> Two identical trading systems (for long and short deals) based on the ColorPEMA indicator signals that can be configured in different ways within a single EA with an ability to change the volume of a forthcoming trade depending on the results of the previous trades for this trading system

## Description

Two identical trading systems (for long and short deals) based on the [ColorPEMA\_Digit](/en/code/23426 "ColorJFatl_Digit - indicator for MetaTrader 5") indicator signals that can be configured in different ways within a single EA with an ability to change the volume of a forthcoming trade depending on the results of the previous trades for this trading system. This EA is the further development of trading system [Exp\_ColorPEMA\_Digit\_Tm\_Plus](/en/code/23441). The blocks for opening and closing long and short positions have become absolutely independent on each other; and for each of the two trading directions, the blocks of the input variables of the EA have been added to be able to change the volumes of positions to be opened:

```
input uint    L_TotalMMTriger=5;    //L number of the last Buy deals to calculate stop loss
input uint    L_LossMMTriger=3;     //L number of losing Buy deals to reduce MM
input double  L_SmallMM=0.01;       //L Share of a deposit in a deal in case of loss
input double  L_MM=0.1;             //L Share of a deposit in a deal during normal trading
input MarginMode L_MMMode=LOT;      //L lot setting mode
```

and

```
input uint    S_TotalMMTriger=5;    //S number of the last Sell deals to calculate stop loss
input uint    S_LossMMTriger=3;     //S number of losing Sell deals to reduce MM
input double  S_SmallMM=0.01;       //S Share of a deposit in a deal in case of loss
input double  S_MM=0.1;             //S Share of a deposit in a deal during normal trading
input MarginMode S_MMMode=LOT;      //S lot setting mode
```

In case of such inputs and when selecting from the last five trades, three of which are loss-making in a single direction, the EA opens the next trade in the same direction having the volume of 0.01 lot. If there are less than three loss-making trades out of the last five ones, the position volume is 0.1.

For the EA to operate, the compiled files of indicator **ColorPEMA\_Digit.ex5** should be in **<terminal\_data\_directory>\MQL5\Indicators**.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Sample deals on the chart with symmetrical settings.](https://c.mql5.com/18/290/0TesterGraph__1.png "Fig. 1. Sample deals on the chart with symmetrical settings.")

Testing results at EURAUD H12 over the year 2017:

![Fig. 2. Testing results chart.](https://c.mql5.com/18/290/aTesterGraphReport__1.png "Fig. 2. Testing results chart.")

Fig. 2. Testing results chart.
