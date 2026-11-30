# Exp_i-KlPrice_Vol_Direct

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T12:54Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22871
- **Fichiers** : `Exp_i-KlPrice_Vol_Direct.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `i-KlPrice_Vol_Direct.mq5`

> A trading system based on the signals of indicator i-KlPrice_Vol_Direct

## Description

A trading system based on the signals of indicator [i-KlPrice\_Vol\_Direct](/en/code/22759 "Trend_Intensity_Index - an indicator for MetaTrader 5"). Trading signals are formed when a bar closes if the histogram direction has changed (which is displayed by five-pointed stars changing their color).

This Expert Advisor requires the compiled **i-KlPrice\_Vol\_Direct.ex5** indicator file in order to run. Place it to **<terminal\_data\_folder>\MQL5\Indicators**.

Default Expert Advisor's input parameters have been used during the tests shown below.

![Fig1. Sample deals on the chart](https://c.mql5.com/18/289/zTesterGraph__1.png "Fig1. Sample deals on the chart")

Fig1. Sample deals on the chart

Test results for GBPJPY D1 over the year 2017:

![Fig. 2. Testing results chart](https://c.mql5.com/18/289/6TesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
