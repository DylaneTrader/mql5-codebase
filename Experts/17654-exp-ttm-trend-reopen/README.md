# Exp_ttm-trend_ReOpen

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-03-22T16:14Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17654
- **Fichiers** : `Exp_ttm-trend_ReOpen.mq5`, `TradeAlgorithms.mqh`, `ttm-trend.mq5`

> The Exp_ttm-trend_ReOpen trading system based on the signals of the ttm-trend indicator with trend following scaling.

## Description

The Exp\_ttm-trend\_ReOpen trading system based on the signals of the [TTM-Trend](/en/code/2119 "TTM-Trend - indicator for MetaTrader 5") indicator with trend following scaling. A trade signal is formed at the bar closure, if a colored bar appears, which is an indication of trend change. Further, it scales the volume of the opened position if the profit points of the last deal in the position exceed the threshold specified in the EA input parameters.

Information on position scaling is stored in string comment to the trade in the format of: *number of scales / price of last deal / volume of last deal*.

In order to properly compile the Expert Advisor, you should save the ChandelExitSign.ex5 compiled file to the *<terminal\_data\_folder>\MQL5\Indicators* folder.

After compilation, the Exp\_ttm-trend\_ReOpen.ex5 expert file contains the ttm-trend.ex5 indicator as a [resource](/en/docs/runtime/resources "Resources"), and therefore, it is not required to be present in the terminal folder for the compiled EA to work! For this purpose, the corresponding code has been added to the EA code in order to include this indicator in the expert's executable file.

The indicator executable file has been added as resources at the global scope

```
//---- Include the indicator in the EA code as resource
#resource \\Indicators\\ttm-trend.ex5
```

Changed the string paths to the indicators used as resources in the block of the OnInit() function

```
//---- Getting the ttm-trend indicator handle
   InpInd_Handle=iCustom(Symbol(),InpInd_Timeframe,"::Indicators\\ttm-trend",CompBars);
```

Thus, the compiled executable file of the expert can be used on other trade terminals on its own without the indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig1. Examples of deals on the chart](https://c.mql5.com/18/280/oTesterGraph__1.png "Fig1. Examples of deals on the chart")

Fig1. Examples of deals on the chart

Testing results for 2015 at EURAUD H12:

![Fig.2. Chart of testing results](https://c.mql5.com/18/280/bTesterGraphReport__1.png "Fig.2. Chart of testing results")

Fig.2. Chart of testing results
