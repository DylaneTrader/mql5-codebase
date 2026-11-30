# Exp_XBullsBearsEyes_Vol_Direct

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-18T19:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22607
- **Fichiers** : `Exp_XBullsBearsEyes_Vol_Direct.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `XBullsBearsEyes_Vol_Direct.mq5`

> The trading system based on XBullsBearsEyes_Vol_Direct indicator signals

## Description

The trading system based on the signals of the [XBullsBearsEyes\_Vol\_Direct](/en/code/22584/203834#!tab=code "Trend_Intensity_Index - indicator for MetaTrader 5") indicator. Trading signals are formed when a bar closes if the histogram direction has changed (which is displayed by five-pointed stars changing their color).

For the generated EA to operate correctly, the compiled **XBullsBearsEyes\_Vol\_Direct.ex5** indicator file should be available in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/289/3TesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2017 at EURAUD H4:

![Fig. 2. Test results chart](https://c.mql5.com/18/289/1TesterGraphReport__1.png "Fig. 2. Test results chart")  

Fig. 2. Test results chart
