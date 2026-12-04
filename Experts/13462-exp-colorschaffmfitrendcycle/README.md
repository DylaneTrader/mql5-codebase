# Exp_ColorSchaffMFITrendCycle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-08-14T15:21Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13462
- **Fichiers** : `exp_colorschaffmfitrendcycle.mq5`, `tradealgorithms.mqh`, `colorschaffmfitrendcycle.mq5`

> The Exp_ColorSchaffMFITrendCycle Expert Advisor is based on the ColorSchaffMFITrendCycle oscillator change of position relative to the overbought and oversold levels.

## Description

The Exp\_ColorSchaffMFITrendCycle Expert Advisor is based on the [ColorSchaffMFITrendCycle](/en/code/13440) oscillator change of position relative to the overbought and oversold levels. The signal is formed when a bar is closing if there is a level breakthrough.

This Expert Advisor requires the compiled indicator file ColorSchaffMFITrendCycle.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/272/mTesterGraph__3.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 on USDJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/272/hTesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
