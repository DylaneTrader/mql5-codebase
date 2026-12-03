# Exp_Trigger_Line

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:39Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16615
- **Fichiers** : `Exp_Trigger_Line.mq5`, `TradeAlgorithms.mqh`, `Trigger_Line.mq5`

> The Exp_Trigger_Line Expert Advisor based on signals of the Trigger_Line indicator.

## Description

The Exp\_Trigger\_Line is based on the signals of the [Trigger\_Line](/en/code/16603) indicator. The signal is formed when a bar is closing if there is crossing of the main and signal lines of the indicator, and if there is a change in the indicator cloud color.

This Expert Advisor requires the compiled indicator file Trigger\_Line.ex5 in order to run. Place it to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/193/xTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 at GBPUSD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/193/pTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
