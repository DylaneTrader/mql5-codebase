# Exp_Iin_MA_Signal_MMRec

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T15:57Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21969
- **Fichiers** : `Exp_Iin_MA_Signal_MMRec.mq5`, `TradeAlgorithms.mqh`, `Iin_MA_Signal.mq5`

> The trading system based on the Iin_MA_Signal indicator signals with an ability to change the volume of a forthcoming trade depending on the results of the previous trades for this trading system

## Description

The trading system based on the [Iin\_MA\_Signal](/en/code/21874 "ColorXPWMA_Digit - indicator for MetaTrader 5") indicator signals with an ability to change the volume of a forthcoming trade depending on the results of the previous trades for this trading system. Trading signals are formed when a bar closes if a trend has changed (which is displayed by the indicator color label).

The block of input EA variables is added for managing volumes of opened positions:

```
input uint    BuyTotalMMTriger=5; // The number of the last Buy deals to calculate stop loss
input uint    BuyLossMMTriger=3;  // The number of losing Buy deals to reduce MM
input uint    SellTotalMMTriger=5;// The number of the last Sell deals to calculate stop loss
input uint    SellLossMMTriger=3; // The number of losing Sell deals to reduce MM
input double  SmallMM_=0.01;      // Share of a deposit in a deal in case of loss
input double  MM=0.1;             // Share of a deposit in a deal during normal trading
input MarginMode MMMode=LOT;      // Lot value determining method
```

In case of such inputs and when selecting from the last five trades, three of which are loss-making in a single direction, the EA opens the next trade in the same direction having the volume of 0.01 lot. If there are less than three loss-making trades out of the last five ones, the position volume is 0.1.

This EA is a further refining of the [Exp\_Iin\_MA\_Signal](/en/code/21886) EA. The block of EA inputs has been added to the code and the position opening/closing block has been changed:

```
//---- Deal execution
//---- Closing a long position by magic number
   BuyPositionClose_M(BUY_Close,Symbol(),Deviation_,BuyMagic);

//---- Closing a short position by magic number  
   SellPositionClose_M(SELL_Close,Symbol(),Deviation_,SellMagic);

   double mm;
//---- Opening a long position by magic number
   if(BUY_Open)
     {
      mm=BuyTradeMMRecounterS(BuyMagic,BuyTotalMMTriger,BuyLossMMTriger,SmallMM_,MM); // define the long position volume depending on the results of previous deals
      BuyPositionOpen_M1(BUY_Open,Symbol(),UpSignalTime,mm,MMMode,Deviation_,StopLoss_,TakeProfit_,BuyMagic);
     }

//---- Opening a long position by magic number
   if(SELL_Open)
     {
      mm=SellTradeMMRecounterS(SellMagic,SellTotalMMTriger,SellLossMMTriger,SmallMM_,MM); // define the short position volume depending on the results of previous deals
      SellPositionOpen_M1(SELL_Open,Symbol(),DnSignalTime,mm,MMMode,Deviation_,StopLoss_,TakeProfit_,SellMagic);
     }
```

For the generated EA to operate correctly, the compiled **Iin\_MA\_Signal.ex5** indicator file should be available in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters without stops have been used during tests shown below.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/287/zTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

GBPJPY H1 testing results over the year of 2017:

![Fig. 2. Test results chart](https://c.mql5.com/18/287/zTesterGraphReport__1.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
