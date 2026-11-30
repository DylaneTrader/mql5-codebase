# Exp_Skyscraper_Fix_ColorAML

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T18:18Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22346
- **Fichiers** : `Exp_Skyscraper_Fix_ColorAML.mq5`, `TradeAlgorithms.mqh`, `ColorAML.mq5`, `Skyscraper_Fix.mq5`

> Two independent trading systems applying Skyscraper_Fix and AbsolutelyNoLagLWMA indicators in a single Expert Advisor

## Description

Two independent trading systems applying [Skyscraper\_Fix](/en/code/22288 "BrainTrend2_V2 - indicator for MetaTrader 5") and [ColorAML](/en/code/1026) indicators in a single EA. Trading signals are formed when a bar closes if a trend has changed (which is displayed by any of the two indicators changing its color).

For the generated EA to operate correctly, the compiled files of the **Skyscraper\_Fix.ex5** and **ColorAML.ex5** indicators should be present in the **<terminal\_data\_directory>\MQL5\Indicators**.

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/288/fTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for GBPJPY H4 over the year 2017:

![Fig. 2. Test results chart](https://c.mql5.com/18/288/rTesterGraphReport__1.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
