# Exp_ColorZerolagTriX

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-07-03T11:52Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13214
- **Fichiers** : `exp_colorzerolagtrix.mq5`, `tradealgorithms.mqh`, `colorzerolagtrix.mq5`

> The Exp_ColorZerolagTriX Expert Advisor enters the market when the ColorZerolagTriX indicator cloud changes its color.

## Description

The Exp\_ColorZerolagTriX Expert Advisor enters the market when the [ColorZerolagTriX](/en/code/13213) indicator cloud changes its color. The signal is formed when a bar is closing if the oscillator has crossed its signal line.

This Expert Advisor requires the compiled indicator file ColorZerolagTriX.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/272/0TesterGraph__2.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 on GBPJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/272/tTesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
