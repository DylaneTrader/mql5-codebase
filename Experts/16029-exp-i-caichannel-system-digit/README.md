# Exp_i-CAiChannel_System_Digit

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-10-10T15:38Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16029
- **Fichiers** : `Exp_i-CAiChannel_System_Digit.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `i-CAiChannel_System_Digit.mq5`

> The breakthrough trading system based on the signals of the i-CAiChannel_System_Digit indicator.

## Description

The breakthrough trading system based on the signals of the [i-CAiChannel\_System\_Digit](/en/code/16014) indicator. The signal is formed when a bar is closing if there has been the occurrence of a colored bar, and the previous bar had the opposite color or no color at all.

This Expert Advisor requires the compiled indicator file i-CAiChannel\_System\_Digit.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/277/xTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2015 on GBPJPY H12:

![Fig. 2. Testing results chart](https://c.mql5.com/18/277/vTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
