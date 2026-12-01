# Exp_Trading_Channel_Index

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-09-27T15:58Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21829
- **Fichiers** : `Exp_Trading_Channel_Index.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `Trading_Channel_Index.mq5`

> A trading system based on the Trading_Channel_Index oscillator signals.

## Description

A trading system based on the [Trading\_Channel\_Index](/en/code/21675 "Trading_Channel_Index - an indicator for MetaTrader 5") oscillator signals. A trading signal is formed at the bar close time, if the indicator enters the oversold or overbought area (which is displayed by a change in the indicator color).

For the generated EA to operate correctly, the compiled **Trading\_Channel\_Index.ex5** indicator file must be available under the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters with stops have been used during tests shown below.

![Fig. 1. Example trades on the chart](https://c.mql5.com/18/287/8TesterGraph__1.png "Fig. 1. Example trades on the chart")

Fig. 1. Example trades on the chart

GBPJPY H2 testing results over the year of 2017:

![Fig. 2. Test results chart](https://c.mql5.com/18/287/nTesterGraphReport__1.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
