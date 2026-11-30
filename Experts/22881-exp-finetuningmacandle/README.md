# Exp_FineTuningMACandle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T12:53Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22881
- **Fichiers** : `Exp_FineTuningMACandle.mq5`, `TradeAlgorithms.mqh`, `FineTuningMACandle.mq5`

> A trading system based on the signals of indicator FineTuningMACandle

## Description

A trading system based on the signals of indicator [FineTuningMACandle](/en/code/22685 "Trend_Intensity_Index - an indicator for MetaTrader 5"). The signal is formed when a bar is closing if there is change in candle direction maintaining change of its color.

For the generated EA to operate correctly, the compiled **FineTuningMACandle.ex5** indicator file should be available in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters have been used during the tests shown below.

![Fig1. Sample deals on the chart](https://c.mql5.com/18/289/qTesterGraph__1.png "Fig1. Sample deals on the chart")

Fig1. Sample deals on the chart

Testing results for 2017 on EURJPY H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/289/iTesterGraphReport__1.png "Fig. 2. Testing results chart")  

Fig. 2. Testing results chart
