# Exp_ColorZerolagJJRSX

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-11-02T15:21Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13854
- **Fichiers** : `exp_colorzerolagjjrsx.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorzerolagjjrsx.mq5`, `jjrsx.mq5`

> The Exp_ColorZerolagJJRSX Expert Advisor enters the market when the ColorZerolagJJRSX indicator cloud changes its color.

## Description

The Exp\_ColorZerolagJJRSX Expert Advisor enters the market when the [ColorZerolagJJRSX](/en/code/13841) indicator cloud changes its color. The signal is formed when a bar is closing if the oscillator has crossed its signal line.

Place JJRSX.ex5 and ColorZerolagJJRSX.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/273/sTesterGraph__1.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 on GBPJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/273/sTesterGraphReport__1_en__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
