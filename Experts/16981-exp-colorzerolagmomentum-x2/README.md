# Exp_ColorZerolagMomentum_X2

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-26T09:08Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16981
- **Fichiers** : `Exp_ColorZerolagMomentum_X2.mq5`, `TradeAlgorithms.mqh`, `ColorZerolagMomentum.mq5`, `ColorZerolagMomentum_HTF.mq5`

> The Exp_ColorZerolagMomentum_X2 trend trading system based on the signals from two ColorZerolagMomentum indicators.

## Description

The Exp\_ColorZerolagMomentum\_X2 trend trading system based on the signals from two [ColorZerolagMomentum](/en/code/13309) indicators. The first indicator determines the direction of the slow trend based on the position of the main and signal lines. The second indicator determines the moment for opening a trade, when the lines are crossed or touched. The signal is formed when a bar is closing if two conditions are met:

1. Signals of the fast and slow trend match;
2. Direction of the fast trend has changed.

**Input parameters for the Expert Advisor:**

//+-------------------------------------------------+  
//| Input parameters of the EA indicator           |  
//+-------------------------------------------------+  
input string Trade="Trade management";    //+============== TRADE MANAGEMENT ==============+    
input double MM=0.1;               //Share of a deposit in a deal  
input MarginMode MMMode=LOT;      //lot value detection method  
input uint    StopLoss\_=1000;      //Stop Loss in points  
input uint    TakeProfit\_=2000;    //Take Profit in points  
input string MustTrade="Trade permissions";    //+============== TRADE PERMISSION ==============+    
input int    Deviation\_=10;       //max. price deviation in points  
input bool   BuyPosOpen=true;     //Permission to enter long position  
input bool   SellPosOpen=true;    //Permission to enter short position  
//+-------------------------------------------------+  
//| Input parameters of the filter indicator        |  
//+-------------------------------------------------+  
input string Filter="PARAMETERS FOR SLOW TREND";    //+============== PARAMETERS FOR SLOW TREND ==============+    
input ENUM\_TIMEFRAMES TimeFrame=PERIOD\_H6;  //1 Chart period for the trend  
input uint    smoothing=15;  
input ENUM\_APPLIED\_PRICE IPC=PRICE\_CLOSE;//Applied price  
//----  
input double Factor1=0.05;  
input uint    Momentum\_period1=8;  
//----  
input double Factor2=0.10;  
input uint    Momentum\_period2=21;  
//----  
input double Factor3=0.16;  
input uint    Momentum\_period3=34;  
//----  
input double Factor4=0.26;  
input int    Momentum\_period4=55;  
//----  
input double Factor5=0.43;  
input uint    Momentum\_period5=89;  
input uint SignalBar=1; //bar index for getting an entry signal  
input bool   BuyPosClose=true;     //Permission to exit long positions by trend  
input bool   SellPosClose=true;    //Permission to exit short positions by trend  
//+-------------------------------------------------+  
//| Input parameters of the entry indicator         |  
//+-------------------------------------------------+  
input string Input="ENTRY PARAMETERS";       //+=============== ENTRY PARAMETERS ===============+    
input ENUM\_TIMEFRAMES TimeFrame\_=PERIOD\_M30;  //2 Chart period for the entry  
input uint    smoothing\_=15;  
input ENUM\_APPLIED\_PRICE IPC\_=PRICE\_CLOSE;//Applied price  
//----  
input double Factor1\_=0.05;  
input uint    Momentum\_period1\_=8;  
//----  
input double Factor2\_=0.10;  
input uint    Momentum\_period2\_=21;  
//----  
input double Factor3\_=0.16;  
input uint    Momentum\_period3\_=34;  
//----  
input double Factor4\_=0.26;  
input int    Momentum\_period4\_=55;  
//----  
input double Factor5\_=0.43;  
input uint    Momentum\_period5\_=89;  
input uint SignalBar\_=1;//bar index for getting an entry signal  
input bool   BuyPosClose\_=false;     //Permission to exit long positions by signal  
input bool   SellPosClose\_=false;    //Permission to exit short positions by signal  
//+-------------------------------------------------+

String parameters with text in the code of input parameters are only for better visualization of the input parametera window of the expert.

The ColorZerolagMomentum\_HTF indicators in the EA are intended only for a more convenient visualization of trends in the strategy tester, in other operation modes they are inactive.

Place ColorZerolagMomentum.ex5 and ColorZerolagMomentum\_HTF.ex5 compiled files to the *<terminal\_data\_folder>\MQL5\Indicators*.

After compilation, the Exp\_ColorZerolagMomentum.ex5 expert file contains the ColorZerolagMomentum.ex5 and ColorZerolagMomentum\_HTF.ex5 indicators as [resources](/en/docs/runtime/resources), and therefore, they are not required to be present in the terminal folder for the compiled EA to work! For this purpose, the corresponding code has been added to the EA code in order to include these indicators in the expert's executable file.

The indicator executable files have been added as resources at the global scope

//---- Include the indicators in the EA code as resources  
#resource "\\Indicators\\ColorZerolagMomentum.ex5"   
#resource "\\Indicators\\ColorZerolagMomentum\_HTF.ex5"

Changed the string paths to the indicators used as resources in the block of the OnInit() function

//---- getting handle of the ColorZerolagMomentum indicator  
   InpInd\_Handle=iCustom(Symbol(),TimeFrame,"::Indicators\\ColorZerolagMomentum",  
                         smoothing,IPC,Factor1,Momentum\_period1,Factor2,Momentum\_period2,Factor3,Momentum\_period3,Factor4,Momentum\_period4,Factor5,Momentum\_period5);  
   if(InpInd\_Handle==INVALID\_HANDLE)  
     {  
      Print(" Failed to get handle of the ColorZerolagMomentum indicator");  
      return(INIT\_FAILED);  
     }  
  
//---- getting handle of the ColorZerolagMomentum indicator  
   InpInd\_Handle\_=iCustom(Symbol(),TimeFrame\_,"::Indicators\\ColorZerolagMomentum",  
                          smoothing\_,IPC\_,Factor1\_,Momentum\_period1\_,Factor2\_,Momentum\_period2\_,Factor3\_,Momentum\_period3\_,Factor4\_,Momentum\_period4\_,Factor5\_,Momentum\_period5\_);  
   if(InpInd\_Handle\_==INVALID\_HANDLE)  
     {  
      Print(" Failed to get handle of the ColorZerolagMomentum indicator");  
      return(INIT\_FAILED);  
     }  
  
   if(MQLInfoInteger(MQL\_VISUAL\_MODE))  
     {  
      //---- getting handle of the ColorZerolagMomentum\_HTF indicator  
      int Ind\_Handle=iCustom(Symbol(),Period(),"::Indicators\\ColorZerolagMomentum\_HTF",TimeFrame,  
                             smoothing,IPC,Factor1,Momentum\_period1,Factor2,Momentum\_period2,Factor3,Momentum\_period3,Factor4,Momentum\_period4,Factor5,Momentum\_period5);  
      if(Ind\_Handle==INVALID\_HANDLE)  
        {  
         Print(" Failed to get handle of the ColorZerolagMomentum\_HTF indicator");  
         return(INIT\_FAILED);  
        }  
      //---- getting handle of the ColorZerolagMomentum\_HTF indicator  
      Ind\_Handle=iCustom(Symbol(),Period(),"::Indicators\\ColorZerolagMomentum\_HTF",TimeFrame\_,  
                         smoothing\_,IPC\_,Factor1\_,Momentum\_period1\_,Factor2\_,Momentum\_period2\_,Factor3\_,Momentum\_period3\_,Factor4\_,Momentum\_period4\_,Factor5\_,Momentum\_period5\_);  
      if(Ind\_Handle==INVALID\_HANDLE)  
        {  
         Print(" Failed to get handle of the ColorZerolagMomentum\_HTF indicator");  
         return(INIT\_FAILED);  
        }  
  
     }

Thus, the compiled executable file of the expert can be used on other trade terminals on its own without the indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/279/pTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 on GBPJPY, slow trend on H6, entry by fast trend on M30:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/279/0TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
