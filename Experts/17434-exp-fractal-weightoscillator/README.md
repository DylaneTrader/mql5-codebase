# Exp_Fractal_WeightOscillator

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-03-02T11:51Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17434
- **Fichiers** : `Exp_Fractal_WeightOscillator.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `Fractal_WeightOscillator.mq5`, `Fractal_WeightOscillator_HTF.mq5`

> The simplest EA based on the Fractal_WeightOscillator weighted oscillator.

## Description

**Real Author:** Vladimir Khlystov

The simplest EA based on the [Fractal\_WeightOscillator weighted oscillator](/en/code/17109). Sells at downward crossing of the oscillator overbought level, buys at the upward crossing of oscillator oversold level. The signal is formed at the close of a bar, if the level is crossed.

The Fractal\_WeightOscillator\_HTF indicator in the EA is intended only for a more convenient visualization of trends in the strategy tester, in other operation modes it is inactive.

Place Fractal\_WeightOscillator.ex5 and Fractal\_WeightOscillator\_HTF.ex5 compiled files to the *<terminal\_data\_folder>\MQL5\Indicators*.

After compilation, the Exp\_Fractal\_WeightOscillator.ex5 expert file contains the Fractal\_WeightOscillator.ex5 and Fractal\_WeightOscillator\_HTF.ex5 indicators as [resources](/en/docs/runtime/resources), and therefore, they are not required to be present in the terminal folder for the compiled EA to work! For this purpose, the corresponding code has been added to the EA code in order to include these indicators in the expert's executable file.

The indicator executable files have been added as resources at the global scope

//---- Include the indicators in the EA code as resources  
#resource "\\Indicators\\Fractal\_WeightOscillator.ex5"  
#resource "\\Indicators\\Fractal\_WeightOscillator\_HTF.ex5"

Changed the string paths to the indicators used as resources in the block of the OnInit() function

//---- getting the Fractal\_WeightOscillator handle  
   InpInd\_Handle=iCustom(Symbol(),InpInd\_Timeframe,"::Indicators\\Fractal\_WeightOscillator",  
                         e\_period,normal\_speed,RSIWeight,RSIPrice,MFIWeight,MFIPrice,MFIVolumeType,  
                         WPRWeight,DeMarkerWeight,bMA\_Method,bLength,bPhase,HighLevel,LowLevel);  
   if(InpInd\_Handle==INVALID\_HANDLE)  
     {  
      Print(" Failed to get handle of the Fractal\_WeightOscillator indicator");  
      return(INIT\_FAILED);  
     }  
  
//---- Getting the handle of the Fractal\_WeightOscillator\_HTF indicator for visualization in the strategy tester  
   if(MQLInfoInteger(MQL\_VISUAL\_MODE))  
     {  
      //---- getting the handle of the Fractal\_WeightOscillator\_HTF indicator  
      int Ind\_Handle=iCustom(Symbol(),Period(),"::Indicators\\Fractal\_WeightOscillator\_HTF",InpInd\_Timeframe,  
                             e\_period,normal\_speed,RSIWeight,RSIPrice,MFIWeight,MFIPrice,MFIVolumeType,  
                             WPRWeight,DeMarkerWeight,bMA\_Method,bLength,bPhase,HighLevel,LowLevel);  
      if(Ind\_Handle==INVALID\_HANDLE)  
        {  
         Print(" Failed to get the handle of the Fractal\_WeightOscillator\_HTF indicator");  
         return(INIT\_FAILED);  
        }  
     }

Thus, the compiled executable file of the expert can be used on other trade terminals on its own without the indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/280/GBPUSDH6__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 on GBPUSD H6:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/280/2TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
