# Exp_Color_PEMA_Envelopes_Digit_System

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-11-03T11:30Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18748
- **Fichiers** : `Exp_Color_PEMA_Envelopes_Digit_System.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `Color_PEMA_Envelopes_Digit_System.mq5`

> A breakout trading system based on the signals of the Color_PEMA_Envelopes_Digit_System indicator.

## Description

A breakout trading system based on the signals of the [Color\_PEMA\_Envelopes\_Digit\_System](/en/code/18656 "Color_PEMA_Envelopes_Digit_System - indicator for MetaTrader 5") indicator. A signal is formed when a bar is closing, if a colored bar has occurred, while the previous bar had the opposite color or no color at all.

The Expert Advisor uses the compiled indicator file Color\_PEMA\_Envelopes\_Digit\_System.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default input parameters of the Expert Advisor were used during the tests shown below. Stop Loss and Take Profit were not used during testing.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/281/pTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 at GBPUSD H12:

![Fig. 2. Testing results chart](https://c.mql5.com/18/281/9TesterGraphReport__3.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
