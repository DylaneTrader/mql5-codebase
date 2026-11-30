# Exp_XDeMarker_Histogram_Vol_Direct

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T18:27Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22260
- **Fichiers** : `Exp_XDeMarker_Histogram_Vol_Direct.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `XDeMarker_Histogram_Vol_Direct.mq5`

> The trading system based on XDeMarker_Histogram_Vol_Direct indicator signals

## Description

The trading system based on the signals of the [XDeMarker\_Histogram\_Vol\_Direct](/en/code/22066 "Trend_Intensity_Index - indicator for MetaTrader 5") indicator. Trading signals are formed when a bar closes if the histogram direction has changed (which is displayed by five-pointed stars changing their color).

For the generated EA to operate correctly, the compiled **XDeMarker\_Histogram\_Vol\_Direct.ex5** indicator file should be available in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters without stops have been used during tests shown below.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/288/iTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for USDJPY H4 over the year 2017:

![Fig. 2. Test results chart](https://c.mql5.com/18/288/2TesterGraphReport__1.png "Fig. 2. Test results chart")   

Fig. 2. Test results chart
