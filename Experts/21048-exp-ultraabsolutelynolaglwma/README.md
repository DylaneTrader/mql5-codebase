# Exp_UltraAbsolutelyNoLagLwma

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-07-09T13:31Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21048
- **Fichiers** : `Exp_UltraAbsolutelyNoLagLwma.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `UltraAbsolutelyNoLagLwma.mq5`

> A trading system using oscillator UltraAbsolutelyNoLagLwma.

## Description

A trading system using oscillator [UltraAbsolutelyNoLagLwma](/en/code/20975 "UltraAbsolutelyNoLagLwma - an indicator for MetaTrader 5"). Signal is formed when a bar is closing, if the oscillator color changes from any of many red or green variances for the opposite one. Positions are closed either by pending orders or when the indicator bar color changes.

For the EA to operate, the compiled **UltraAbsolutelyNoLagLwma.ex5** indicator file must be in the <terminal\_data\_folder>\MQL5\Indicators folder.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/285/nTesterGraph__3.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2016 at GBPUSD H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/285/bTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
