# Exp_ColorJFatl_Digit_ReOpen

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T17:04Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16872
- **Fichiers** : `Exp_ColorJFatl_Digit_ReOpen.mq5`, `SmoothAlgorithms.mqh`, `tradealgorithms.mqh`, `ColorJFatl_Digit.mq5`

> The Exp_ColorJFatl_Digit_ReOpen trading system is based on the ColorJFatl_Digit indicator color change with adding to trend-following positions.

## Description

The Exp\_ColorJFatl\_Digit\_ReOpen trading system is based on the [ColorJFatl\_Digit](/en/code/15735) indicator color change with adding to trend-following positions. A trade signal forms at a bar closing if the indicator line color changes. Its volume is then further increased if profit in points increases a threshold fixed in the EA inputs.

The data on addings are stored in a string comment to a position in the following format: *number of addings/last trade price/last trade volume*.

This Expert Advisor requires the compiled indicator file ColorJFatl\_Digit.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of trades on the chart](https://c.mql5.com/18/279/6TesterGraph__1.png "Fig.1. Examples of trades on the chart")

Fig.1. Examples of trades on the chart

Testing results for 2015 at EURUSD H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/279/vTesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
