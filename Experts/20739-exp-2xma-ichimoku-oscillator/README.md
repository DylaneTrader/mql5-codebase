# Exp_2XMA_Ichimoku_Oscillator

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-06-16T11:10Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20739
- **Fichiers** : `Exp_2XMA_Ichimoku_Oscillator.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `2XMA_Ichimoku_Oscillator.mq5`, `XMA_Ichimoku.mq5`

> A trading system based on the 2XMA_Ichimoku_Oscilator indicator signals.

## Description

A trading system based on the signals of the [2XMA\_Ichimoku\_Oscilator](/en/code/20615 "2XMA_Ichimoku_Oscillator - an indicator for MetaTrader 5") indicator. The signal is formed when a bar is closing if the indicator direction has changed.

For the generated EA to operate correctly, the compiled files of indicators **XMA\_Ichimoku.ex5** and **2XMA\_Ichimoku\_Oscillator.ex5** in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Note that library file **TradeAlgorithms.mqh** is designed for using EAs with the brokers that offer a **nonzero spread** and a possibility to set Stop Loss and Take Profit **simultaneously with opening** a position. You can download the other versions of this library at [Trade Algorithms](/en/code/1578 "TradeAlgorithms - a library for MetaTrader 5").

The EA default input parameters were used in tests below. Stop Loss and Take Profit were not used in testing.

![Fig. 1. Example trades on the chart](https://c.mql5.com/18/194/hTesterGraph__1.png "Fig. 1. Example trades on the chart")

Fig. 1. Example trades on the chart

Testing results for GBPUSD H1 over the year 2016:

![Fig. 2. Testing results chart](https://c.mql5.com/18/194/uTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
