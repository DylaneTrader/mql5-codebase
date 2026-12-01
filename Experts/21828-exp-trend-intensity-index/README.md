# Exp_Trend_Intensity_Index

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-09-27T15:57Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21828
- **Fichiers** : `Exp_Trend_Intensity_Index.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `Trend_Intensity_Index.mq5`

> A trading system based on the Trend_Intensity_Index oscillator signals.

## Description

A trading system based on the [Trend\_Intensity\_Index](/en/code/21670 "Trend_Intensity_Index - an indicator for MetaTrader 5") oscillator signals. A trading signal is formed at the bar close time, if the indicator enters the oversold or overbought area (which is displayed by a change in the indicator color).

For the generated EA to operate correctly, the compiled **Trend\_Intensity\_Index.ex5** indicator file must be available under the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters with stops have been used during tests shown below.

![Fig. 1. Example trades on the chart](https://c.mql5.com/18/287/aTesterGraph__1.png "Fig. 1. Example trades on the chart")

Fig. 1. Example trades on the chart

Testing results for USDJPY H4 over the year 2017:

![Fig. 2. Test results chart](https://c.mql5.com/18/287/tTesterGraphReport__1.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
