# Exp_ColorZeroLAG_MA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-07-03T11:36Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13194
- **Fichiers** : `exp_colorzerolag_ma.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorzerolag_ma.mq5`

> Expert Advisor based on the ColorZeroLAG_MA indicator change of direction.

## Description

The Exp\_ColorZeroLAG\_MA Expert Advisor is based on the [ColorZeroLAG\_MA](/en/code/13175) indicator change of direction. The signal is formed when a bar is closing if there is change in Moving Average direction.

This Expert Advisor requires the compiled indicator file ColorZeroLAG\_MA.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/191/0TesterGraph__1.png "Fig. 1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 on USDJPY H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/191/qTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig.2. Testing results chart
