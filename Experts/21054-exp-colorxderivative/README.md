# Exp_ColorXDerivative

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-07-09T13:34Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21054
- **Fichiers** : `Exp_ColorXDerivative.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorXDerivative.mq5`

> A trading system based on the signals of indicator ColorXDerivative.

## Description

A trading system based on the signals of the [ColorXDerivative](/en/code/20999 "ColorXDerivative - an indicator for MetaTrader 5") indicator. The signal is formed when a bar is closing if there is a change in the oscillator direction.

For the EA to operate correctly, the compiled file of indicator **ColorXDerivative.ex5** must be in the <terminal\_data\_directory>\MQL5\Indicators folder.

In the texts below, the default inputs of the EA are used. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/285/sTesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for GBPUSD H12 over the year 2016:

![Fig. 2. Testing results chart](https://c.mql5.com/18/285/3TesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
