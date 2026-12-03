# Exp_Fractal_Force_Index

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-26T09:18Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17042
- **Fichiers** : `Exp_Fractal_Force_Index.mq5`, `TradeAlgorithms.mqh`, `Fractal_Force_Index.mq5`, `Fractal_Force_Index_HTF.mq5`

> The simplest EA based on the fractal Force_Index.

## Description

The simplest EA based on the [fractal Force\_Index](/en/code/17008). Sells at downward crossing of indicator zero level, buys at the upward crossing of this level. The signal is formed when a bar is closing if there is crossing of the level.

The Fractal\_Force\_Index\_HTF indicator in the EA is intended only for a more convenient visualization of trends in the strategy tester, in other operation modes it is inactive.

Place Fractal\_Force\_Index.ex5 and Fractal\_Force\_Index\_HTF.ex5 compiled files to the *<terminal\_data\_folder>\MQL5\Indicators*.

After compilation, the Exp\_Fractal\_Force\_Index.ex5 expert file contains the Fractal\_Force\_Index.ex5 and Fractal\_Force\_Index\_HTF.ex5 indicators as [resources](/en/docs/runtime/resources), and therefore, they are not required to be present in the terminal folder for the compiled EA to work! For this purpose, the corresponding code has been added to the EA code in order to include these indicators in the expert's executable file.

The indicator executable files have been added as resources at the global scope

//---- Include the indicators in the EA code as resources  
#resource "\\Indicators\\Fractal\_Force\_Index.ex5"  
#resource "\\Indicators\\Fractal\_Force\_Index\_HTF.ex5"

Changed the string paths to the indicators used as resources in the block of the OnInit() function

//---- getting handle of the Fractal\_Force\_Index indicator  
   InpInd\_Handle=iCustom(Symbol(),InpInd\_Timeframe,"::Indicators\\Fractal\_Force\_Index",e\_period,normal\_speed,MA\_Method,IPC,VolumeType,0);  
   if(InpInd\_Handle==INVALID\_HANDLE)  
     {  
      Print(" Failed to get handle of the Fractal\_Force\_Index indicator");  
      return(INIT\_FAILED);  
     }  
//---- getting handle of the Fractal\_Force\_Index\_HTF indicator for visualization in the strategy tester  
 if(MQLInfoInteger(MQL\_VISUAL\_MODE))  
     {  
      //---- getting handle of the Fractal\_Force\_Index\_HTF indicator  
      int Ind\_Handle=iCustom(Symbol(),Period(),"::Indicators\\Fractal\_Force\_Index\_HTF",InpInd\_Timeframe,e\_period,normal\_speed,MA\_Method,IPC,VolumeType,0);  
      if(Ind\_Handle==INVALID\_HANDLE)  
        {  
         Print(" Failed to get handle of the ColorZerolagMomentum\_HTF indicator");  
         return(INIT\_FAILED);  
        }  
     }

Thus, the compiled executable file of the expert can be used on other trade terminals on its own without the indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/279/fTesterGraph__3.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 on EURJPY H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/279/rTesterGraphReport__3.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
