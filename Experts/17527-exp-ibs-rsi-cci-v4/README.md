# Exp_IBS_RSI_CCI_v4

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-03-02T12:21Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17527
- **Fichiers** : `Exp_IBS_RSI_CCI_v4.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `IBS_RSI_CCI_v4.mq5`

> Trading system using the IBS_RSI_CCI_v4 indicator

## Description

Trading system using the [IBS\_RSI\_CCI\_v4](/en/code/17471 "IBS_RSI_CCI_v4 indicator for MetaTrader 5") indicator. The signal is formed when a bar is closing if there is change in cloud color.

Place IBS\_RSI\_CCI\_v4.ex5 compiled file to the *<terminal\_data\_folder>\MQL5\Indicators*.

After compilation, the Exp\_Fractal\_ADX\_Cloud.ex5 expert file contains the Fractal\_ADX\_Cloud.ex5 indicator as a [resource](/en/docs/runtime/resources "Resources"), and therefore, it is not required to be present in the terminal folder for the compiled EA to work! For this purpose, the corresponding code has been added to the EA code in order to include this indicator in the expert's executable file.

The indicator executable file has been added as resources at the global scope:

#resource \\Indicators\\IBS\_RSI\_CCI\_v4.ex5

Changed the string path to the indicator used as resource in the block of the OnInit() function:

//---- getting handle of the IBS\_RSI\_CCI\_v4 indicator  
 InpInd\_Handle=iCustom(Symbol(),InpInd\_Timeframe,"::Indicators\\IBS\_RSI\_CCI\_v4",IBSPeriod,MAType,RSIPeriod,RSIPrice,CCIPeriod,CCIPrice,porog,MAType\_VKWB,RangePeriod\_VKWB,SmoothPeriod\_VKWB);

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "The TradeAlgorithms library for MetaTrader 5").

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/280/iTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 on GBPUSD H6:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/280/iTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
