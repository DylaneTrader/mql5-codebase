# Exp_Volume_Weighted_MA_Digit_System

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-10-10T14:42Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15889
- **Fichiers** : `Exp_Volume_Weighted_MA_Digit_System.mq5`, `TradeAlgorithms.mqh`, `Volume_Weighted_MA_Digit_System.mq5`

> Trading system based on Volume_Weighted_MA_Digit_System indicator signals.

## Description

Trading system based on [Volume\_Weighted\_MA\_Digit\_System](/en/code/15879) indicator signals. The signal is formed when a bar is closing if there has been the occurrence of a colored bar, and the previous bar had the opposite color or no color at all.

This Expert Advisor requires the compiled indicator file Volume\_Weighted\_MA\_Digit\_System.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/277/8TesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2015 at GBPUSD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/277/pTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
