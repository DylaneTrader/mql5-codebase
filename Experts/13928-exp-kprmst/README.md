# Exp_KPrmSt

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-11-02T16:19Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13928
- **Fichiers** : `exp_kprmst.mq5`, `tradealgorithms.mqh`, `kprmst.mq5`

> The Exp_KPrmSt Expert Advisor with the entry at the intersection of the signal and the oscillator lines of the KPrmSt indicator.

## Description

The Exp\_KPrmSt Expert Advisor with the entry at the intersection of the signal and the oscillator lines of the [KPrmSt](/en/code/1174) indicator. The signal is formed when a bar is closing if the oscillator has crossed its signal line.

This Expert Advisor requires the compiled indicator file KPrmSt.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/273/iTesterGraph__1.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 at USDJPY H6:

![Fig.2. Testing results chart](https://c.mql5.com/18/273/nTesterGraphReport_en__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
