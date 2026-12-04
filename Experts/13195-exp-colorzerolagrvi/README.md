# Exp_ColorZerolagRVI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-07-03T11:39Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13195
- **Fichiers** : `exp_colorzerolagrvi.mq5`, `tradealgorithms.mqh`, `colorzerolagrvi.mq5`

> The Exp_ColorZerolagRVI Expert Advisor enters the market when the ColorZerolagRVI indicator cloud changes its color.

## Description

The Exp\_ColorZerolagRVI Expert Advisor enters the market when the [ColorZerolagRVI](/en/code/13178) indicator cloud changes its color. The signal is formed when a bar is closing if the oscillator has crossed its signal line.

This Expert Advisor requires the compiled indicator file ColorZerolagRVI.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/272/wTesterGraph__1.png "Fig. 1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 on GBPJPY H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/272/sTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig.2. Testing results chart
