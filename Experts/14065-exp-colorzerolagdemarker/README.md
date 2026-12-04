# Exp_ColorZerolagDeMarker

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-11-03T13:56Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14065
- **Fichiers** : `exp_colorzerolagdemarker.mq5`, `tradealgorithms.mqh`, `colorzerolagdemarker.mq5`

> The Exp_ColorZerolagDeMarker Expert Advisor enters the market when the ColorZerolagDeMarker indicator cloud changes its color.

## Description

The Exp\_ColorZerolagDeMarker Expert Advisor enters the market when the [ColorZerolagDeMarker](/en/code/14052) indicator cloud changes its color. The signal is formed when a bar is closing if the oscillator has crossed its signal line.

This Expert Advisor requires the compiled indicator file ColorZerolagDeMarker.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/274/zTesterGraph__2.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 at GBPJPY H3:

![Fig.2. Testing results chart](https://c.mql5.com/18/274/iTesterGraphReport_en__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
