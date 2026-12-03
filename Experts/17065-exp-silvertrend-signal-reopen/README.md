# Exp_SilverTrend_Signal_ReOpen

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-26T09:22Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17065
- **Fichiers** : `Exp_SilverTrend_Signal_ReOpen.mq5`, `TradeAlgorithms.mqh`, `SilverTrend_Signal.mq5`

> The Exp_SilverTrend_Signal_ReOpen trading system based on the signals of the SilverTrend_Signal indicator with scaling by the trend.

## Description

The Exp\_SilverTrend\_Signal\_ReOpen trading system based on the signals of the [SilverTrend\_Signal](/en/code/459) indicator with scaling by the trend. The signal is formed when a bar is closing if a colored indicator arrow appears. Further, it scales the volume of the opened position if the profit points of the last deal in the position exceed the threshold specified in the EA input parameters.

Information on position scaling is stored in string comment to the trade in the format of: *number of scales / price of last deal / volume of last deal*.

Place SilverTrend\_Signal.ex5 compiled file to the *<terminal\_data\_folder>\MQL5\Indicators*.

After compilation, the Exp\_SilverTrend\_Signal\_ReOpen.ex5 expert file contains the SilverTrend\_Signal.ex5 indicator as a [resource](/en/docs/runtime/resources), and therefore, it is not required to be present in the terminal folder for the compiled EA to work! For this purpose, the corresponding code has been added to the EA code in order to include this indicator in the expert's executable file.

The indicator executable file has been added as resources at the global scope

//---- Include the indicator in the EA code as resource  
#resource \\Indicators\\SilverTrend\_Signal.ex5

Changed the string paths to the indicators used as resources in the block of the OnInit() function

//---- getting SilverTrend\_Signal indicator handle  
 InpInd\_Handle=iCustom(Symbol(),InpInd\_Timeframe,"::Indicators\\SilverTrend\_Signal",SSP,RISK,0);

Thus, the compiled executable file of the expert can be used on other trade terminals on its own without the indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig1. Examples of deals on the chart](https://c.mql5.com/18/279/1TesterGraph__1.png "Fig1. Examples of deals on the chart")

Fig1. Examples of deals on the chart

Testing results for 2015 at EURUSD H4:

![Fig.2. Chart of testing results](https://c.mql5.com/18/279/iTesterGraphReport__3.png "Fig.2. Chart of testing results")

Fig.2. Chart of testing results
