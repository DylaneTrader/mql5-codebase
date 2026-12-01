# Exp_SilverTrend_ColorJFatl_Digit_MMRec

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-07-13T16:09Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21361
- **Fichiers** : `Exp_SilverTrend_ColorJFatl_Digit_MMRec.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorJFatl_Digit.mq5`, `SilverTrend.mq5`

> Two independent trading systems using indicators SilverTrend_V2 and ColorJFatl_Digit within one EA, with an option of changing the size of the future trade depending on the results of the previous ones for this trading system.

## Description

Two independent trading systems using indicators [SilverTrend\_V2](/en/code/20942 "SilverTrend - an indicator for MetaTrader 5") and [ColorJFatl\_Digit](/en/code/15735 "ColorJFatl_Digit - an indicator for MetaTrader 5") within one EA, with an option of changing the size of the future trade depending on the results of the previous ones for this trading system. Signals to open trades by trading systems are formed when a bar is closing, if the trend has changed, displayed through changing the color of any of those two indicators.

To manage the volumes of the positions to be opened, the blocks of the EA inputs were added. For example, in the system using indicator SilverTrend:

```
input uint    A_BuyLossMMTriger=2;  //A number of losing Buy positions to reduce MM
input uint    A_SellLossMMTriger=2; //A number of losing Sell positions to reduce MM
input double  A_SmallMM=0.01;       //A Share of the deposit in a deal, when losing
input double  A_MM=0.1;             //A Share of the deposit in a deal for normal trading
```

With such inputs and if there are two last trades within the same trading direction, the EA will open the next trade in the same direction with the lot size of as little as 0.01. Should at least one of two last trades be non-losing, then the position volume will be 0.1.

Inputs for the trading system using ColorJFatl\_Digit are absolutely the same:

```
input uint    B_BuyLossMMTriger=2;  //B number of losing Buy positions to reduce MM
input uint    B_SellLossMMTriger=2; //B number of losing Sell positions to reduce MM
input double  B_SmallMM=0.01;       //B Share of the deposit in a deal, when losing
input double  B_MM=0.01;            //B Share of the deposit in a deal, when losing
```

For the generated EA to operate correctly, the compiled files of indicators **SilverTrend.ex5** and **ColorJFatl\_Digit.ex5** must be in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

In testing shown below, the EA's default inputs were used with stops.

![Fig 1. Exemplary trades in the chart](https://c.mql5.com/18/286/bTesterGraph__1.png "Fig 1. Exemplary trades in the chart")

Fig 1. Exemplary trades in the chart

Testing results for GBPUSD H6 over the year 2016:

![Fig. 2. Testing results chart](https://c.mql5.com/18/286/iTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
