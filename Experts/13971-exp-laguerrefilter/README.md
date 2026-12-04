# Exp_LaguerreFilter

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-11-03T07:56Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13971
- **Fichiers** : `exp_laguerrefilter.mq5`, `tradealgorithms.mqh`, `laguerrefilter.mq5`

> The Exp_LaguerreFilter Expert Advisor with the entry at the intersection of the fast and the slow lines of the LaguerreFilter indcator.

## Description

The Exp\_LaguerreFilter Expert Advisor with the entry at the intersection of the fast and the slow lines of the [LaguerreFilter](/en/code/598) indicator. The signal is formed when a bar is closing if the oscillator has crossed its signal line.

This Expert Advisor requires the compiled indicator file LaguerreFilter.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/274/bTesterGraph__1.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 at USDJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/274/5TesterGraphReport_en__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
