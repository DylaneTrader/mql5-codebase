# Exp_ColorSchaffMomentumTrendCycle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-08-14T15:24Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13463
- **Fichiers** : `exp_colorschaffmomentumtrendcycle.mq5`, `tradealgorithms.mqh`, `colorschaffmomentumtrendcycle.mq5`

> The Exp_ColorSchaffMomentumTrendCycle Expert Advisor is based on the ColorSchaffMomentumTrendCycle oscillator change of position relative to the overbought and oversold levels.

## Description

The Exp\_ColorSchaffMomentumTrendCycle Expert Advisor is based on the [ColorSchaffMomentumTrendCycle](/en/code/13435) oscillator change of position relative to the overbought and oversold levels. The signal is formed when a bar is closing if there is a level breakthrough.

This Expert Advisor requires the compiled indicator file ColorSchaffMomentumTrendCycle.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/272/qTesterGraph__3.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 on GBPJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/272/aTesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
