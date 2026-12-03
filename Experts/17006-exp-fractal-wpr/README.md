# Exp_Fractal_WPR

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-26T09:13Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17006
- **Fichiers** : `Exp_Fractal_WPR.mq5`, `TradeAlgorithms.mqh`, `Fractal_WPR.mq5`

> The simplest EA based on the fractal WPR.

## Description

**Real Author:** Vladimir Khlystov

The simplest EA based on the [fractal WPR](/en/code/16945). Sells at downward crossing of oscillator overbought level, buys at the upward crossing of oscillator oversold level. The signal is formed when a bar is closing if there is crossing of the level.

Place Fractal\_WPR.ex5 compiled file to the *<terminal\_data\_folder>\MQL5\Indicators*.

After compilation, the Exp\_Fractal\_WPR.ex5 expert file contains the Fractal\_WPR.ex5 indicator as a [resource](/en/docs/runtime/resources), and therefore, it is not required to be present in the terminal folder for the compiled EA to work! For this purpose, the corresponding code has been added to the EA code in order to include this indicator in the expert's executable file.

The indicator executable file has been added as resources at the global scope

//---- Include the indicators in the EA code as resources  
#resource \\Indicators\\Fractal\_WPR.ex5

Changed the string path to the indicator used as resource in the block of the OnInit() function

//---- getting handle of the Fractal\_WPR indicator  
 InpInd\_Handle=iCustom(Symbol(),InpInd\_Timeframe,"::Indicators\\Fractal\_WPR",e\_period,normal\_speed,IPC,0);

Thus, the compiled executable file of the expert can be used on other trade terminals on its own without the indicator.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/279/6TesterGraph__5.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 on AUDUSD H3:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/279/0TesterGraphReport__3.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
