# Exp_AbsolutelyNoLagLwma

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-06-18T10:25Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20794
- **Fichiers** : `Exp_AbsolutelyNoLagLwma.mq5`, `TradeAlgorithms.mqh`, `AbsolutelyNoLagLwma.mq5`

> A trading system based on the AbsolutelyNoLagLwma indicator signals.

## Description

A trading system based on the [AbsolutelyNoLagLwma](/en/code/20775 "AbsolutelyNoLagLWMA - an indicator for MetaTrader 5") indicator signals. The signal is formed when a bar is closing if the indicator direction has changed.

For the generated EA to operate correctly, the compiled **0>AbsolutelyNoLagwma.ex5** indicator file must be in the **<terminal\_data\_directory\MQL5\Indicators** folder.

Note that library file **TradeAlgorithms.mqh** is designed for using EAs with the brokers that offer a **nonzero spread** and a possibility to set Stop Loss and Take Profit **simultaneously with opening** a position. You can download the other versions of this library at [Trade Algorithms](/en/code/1578 "TradeAlgorithms - a library for MetaTrader 5").

The EA default input parameters were used in tests below. Stop Loss and Take Profit were not used in testing.

![Fig. 1. Example trades on the chart](https://c.mql5.com/18/284/6TesterGraph__3.png "Fig. 1. Example trades on the chart")

Fig. 1. Example trades on the chart

Testing results for GBPUSD H4 over the year 2016:

![Fig. 2. Testing results chart](https://c.mql5.com/18/284/aTesterGraphReport__3.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
