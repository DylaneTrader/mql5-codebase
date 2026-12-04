# Exp_Instantaneous_TrendFilter

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-10-13T10:23Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13823
- **Fichiers** : `exp_instantaneous_trendfilter.mq5`, `tradealgorithms.mqh`, `instantaneous_trendfilter.mq5`

> The Exp_Instantaneous_TrendFilter Expert Advisor enters the market when the Instantaneous_TrendFilter indicator cloud changes its color.

## Description

The Exp\_Instantaneous\_TrendFilter Expert Advisor enters the market when the [Instantaneous\_TrendFilter](/en/code/1990) indicator cloud changes its color. The signal is formed when a bar is closing if the oscillator has crossed its signal line.

This Expert Advisor requires the compiled indicator file Instantaneous\_TrendFilter.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/273/tTesterGraph__5.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 on USDJPY H2:

![Fig.2. Testing results chart](https://c.mql5.com/18/273/kTesterGraphReport__3.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
