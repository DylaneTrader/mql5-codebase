# Exp_BrainTrend2_AbsolutelyNoLagLwma

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-07-13T15:25Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21210
- **Fichiers** : `Exp_BrainTrend2_AbsolutelyNoLagLwma.mq5`, `TradeAlgorithms.mqh`, `AbsolutelyNoLagLwma.mq5`, `BrainTrend2_V2.mq5`

> Two independent trading systems using indicators BrainTrend2 and AbsolutelyNoLagLWMA within one EA.

## Description

Two independent trading systems using indicators [BrainTrend2](/en/code/20838 "BrainTrend2_V2 - an indicator for MetaTrader 5") and AbsolutelyNoLagLWMA [within one EA. Signals to open trades by trading systems are formed when a bar is closing, if the trend has changed, displayed through changing the color of any of those two indicators.](/en/code/20775 "AbsolutelyNoLagLWMA - an indicator for MetaTrader 5")

For the generated EA to operate correctly, the compiled files of indicators **BrainTrend2\_V2.ex5** and **AbsolutelyNoLagLwma.ex5** must be in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

The default EA inputs were used in tests below. Stop Loss and Take Profit were not used in testing.

![Fig 1. Exemplary trades in the chart](https://c.mql5.com/18/285/jTesterGraph__1.png "Fig 1. Exemplary trades in the chart")

Fig 1. Exemplary trades in the chart

Testing results for GBPUSD H4 over the year 2016:

![Fig. 2. Testing results chart](https://c.mql5.com/18/285/9TesterGraphReport__3.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
