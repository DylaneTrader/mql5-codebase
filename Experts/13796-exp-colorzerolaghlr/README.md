# Exp_ColorZerolagHLR

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-10-13T10:16Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13796
- **Fichiers** : `exp_colorzerolaghlr.mq5`, `tradealgorithms.mqh`, `colorzerolaghlr.mq5`, `hlr.mq5`

> The Exp_ColorZerolagHLR Expert Advisor enters the market when the ColorZerolagHLR indicator cloud changes its color.

## Description

The Exp\_ColorZerolagHLR Expert Advisor enters the market when the [ColorZerolagHLR](/en/code/13794) indicator cloud changes its color. The signal is formed when a bar is closing if the oscillator has crossed its signal line.

This Expert Advisor requires the compiled indicator files ColorZerolagHLR.ex5 and HLR.ex5 in order to run. Place them in <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/273/uTesterGraph__1.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 on GBPJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/273/5TesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
