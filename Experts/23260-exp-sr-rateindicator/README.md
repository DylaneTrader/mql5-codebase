# Exp_SR-RateIndicator

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-01-02T14:39Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23260
- **Fichiers** : `Exp_SR-RateIndicator.mq5`, `OneSideGaussian.mqh`, `TradeAlgorithms.mqh`, `SR-RateIndicator.mq5`

> A trading system based on the SR-RateIndicator indicator signals

## Description

A trading system based on the [SR-RateIndicator](/en/code/1522) indicator signals. A trade signal is generated at the close of a bar if the color of the histogram has changed from dark to bright pink or lime, i.e. when the indicator has entered the overbought or oversold zone.

For the generated EA to operate correctly, the compiled **SR-RateIndicator.ex5** indicator file should be added in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**.

The EA default input parameters were used in tests below. Stop Loss and Take Profit were not used in testing.

![Fig. 1. Example of trades on the chart](https://c.mql5.com/18/290/2TesterGraph__1.png "Fig. 1. Example of trades on the chart")

Fig. 1. Example of trades on the chart

Testing results for the year 2017, EURUSD H12:

![Fig. 2. Testing results chart](https://c.mql5.com/18/290/xTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
