# Exp_SilverTrend_ColorJFatl_Digit

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-07-13T15:31Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21214
- **Fichiers** : `Exp_SilverTrend_ColorJFatl_Digit.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorJFatl_Digit.mq5`, `SilverTrend.mq5`

> Two independent trading systems using indicators SilverTrend_V2 and ColorJFatl_Digit within one EA.

## Description

Two independent trading systems using indicators [SilverTrend\_V2](/en/code/20942 "SilverTrend - an indicator for MetaTrader 5") and [ColorJFatl\_Digit](/en/code/15735 "ColorJFatl_Digit - an indicator for MetaTrader 5") within one EA. Signals to open trades by trading systems are formed when a bar is closing, if the trend has changed, displayed through changing the color of any of those two indicators.

For the generated EA to operate correctly, the compiled files of indicators **SilverTrend\_V2.ex5** and **ColorJFatl\_Digit.ex5** must be in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

The default EA inputs were used in tests below. Stop Loss and Take Profit were not used in testing.

![Fig 1. Exemplary trades in the chart](https://c.mql5.com/18/285/3TesterGraph__1.png "Fig 1. Exemplary trades in the chart")

Fig 1. Exemplary trades in the chart

Test results for USDCHF H6 over the year 2016:

![Fig. 2. Testing results chart](https://c.mql5.com/18/285/lTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
