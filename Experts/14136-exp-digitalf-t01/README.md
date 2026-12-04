# Exp_DigitalF-T01

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-12-04T09:05Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14136
- **Fichiers** : `exp_digitalf-t01.mq5`, `tradealgorithms.mqh`, `digitalf-t01.mq5`

> The Exp_DigitalF-T01 Expert Advisor enters the market when the DigitalF-T01 indicator cloud changes its color.

## Description

The Exp\_DigitalF-T01 Expert Advisor enters the market when the [DigitalF-T01](/en/code/1925) indicator cloud changes its color. The signal is formed when a bar is closing if the oscillator has crossed its signal line.

This Expert Advisor requires the compiled indicator file DigitalF-T01.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/274/xTesterGraph__1.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 at GBPJPY H3:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/274/rTesterGraphReport_en__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
