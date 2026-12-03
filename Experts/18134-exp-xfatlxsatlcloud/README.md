# Exp_XFatlXSatlCloud

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-05-29T15:40Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18134
- **Fichiers** : `Exp_XFatlXSatlCloud.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `XFatlXSatlCloud.mq5`

> The Exp_XFatlXSatlCloud trading system is based on change of the trend direction displayed by the XFatlXSatlCloud indicator

## Description

The Exp\_XFatlXSatlCloud trading system is based on change of the trend direction displayed by the [XFatlXSatlCloud](/en/code/16163 "XFatlXSatlCloud - indicator for MetaTrader 5") indicator. The signal is formed when a bar is closing if there is change in cloud color of the indicator.

For the proper operation of the generated Expert Advisor, you should place the compiled XFatlXSatlCloud.ex5 indicator file to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/281/4TesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 on GBPUSD H8:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/281/nTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
