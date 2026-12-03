# Exp_2pbIdealMA_ReOpen

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-26T09:06Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16958
- **Fichiers** : `Exp_2pbIdealMA_ReOpen.mq5`, `TradeAlgorithms.mqh`, `2pbIdeal1MA.mq5`, `2pbideal3ma.mq5`

> The Exp_2pbIdealMA EA is based on the crossing of Moving Averages with position scaling according to the trend.

## Description

The Exp\_2pbIdealMA EA is based on the crossing of Moving Averages with position scaling according to the trend. The signal is formed when a bar is closing if there is crossing of speed Moving Average 2pbIdeal1MA with a slow 2pbIdeal3MA. Further, it scales the volume of the opened position if the profit points of the last deal in the position exceed the threshold specified in the EA input parameters. The breakout of the fast Moving Average serves as a signal for a buy. Breakdown — for a sell. Information on position scaling is stored in string comment to the trade in the format of: *number of scales / price of last deal / volume of last deal*.

Place 2pbIdeal1MA.ex5 and 2pbIdeal3MA.ex5 compiled files to the *<terminal\_data\_folder>\MQL5\Indicators*.

After compilation, the Exp\_2pbIdealMA\_ReOpen.ex5 expert file contains the 2pbIdeal1MA.ex5 and 2pbIdeal3MA.ex5 indicators as [resources](/en/docs/runtime/resources), and therefore, they are not required to be present in the terminal folder for the compiled EA to work! For this purpose, the corresponding code has been added to the EA code in order to include these indicators in the expert's executable file.

The indicator executable files have been added as resources at the global scope

//---- Include the indicators in the EA code as resources  
#resource "\\Indicators\\2pbIdeal1MA.ex5"   
#resource "\\Indicators\\2pbIdeal3MA.ex5"

Changed the string paths to the indicators used as resources in the block of the OnInit() function

//---- getting handle of the 2pbIdeal1MA indicator  
 InpInd1\_Handle=iCustom(Symbol(),InpInd\_Timeframe,"::Indicators\\2pbIdeal1MA.ex5",Period1,Period2,0);  
 if(InpInd1\_Handle==INVALID\_HANDLE)  
 {  
 Print("Failed to get the 2pbIdeal1MA indicator handle! Error code=",GetLastError(),".");  
 return(INIT\_FAILED);  
 }  
  
//---- getting handle of the 2pbIdeal3MA indicator  
 InpInd2\_Handle=iCustom(Symbol(),InpInd\_Timeframe,"::Indicators\\2pbIdeal3MA.ex5",PeriodX1,PeriodX2,PeriodY1,PeriodY2,PeriodZ1,PeriodZ2,0);  
 if(InpInd2\_Handle==INVALID\_HANDLE)  
 {  
 Print("Failed to get the 2pbIdeal3MA indicator handle! Error code=",GetLastError(),".");  
 return(INIT\_FAILED);  
 }

Thus, the compiled executable file of the expert can be used on other trade terminals on its own without the indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/279/xTesterGraph__2.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 on GBPJPY H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/279/3TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
