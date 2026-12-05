# Exp_LinearRegSlopeV2

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-14T14:15Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1232
- **Fichiers** : `exp_linearregslopev2.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorlinearregslope_v2.mq5`

> Trading system using the ColorLinearRegSlope_V2 indicator.

## Description

Trading system using the [ColorLinearRegSlope\_V2](/en/code/594) indicator. A signal to perform a deal is formed at bar closing when the band's color of the indicator changes. Exit from the deals is performed either by a pending order, or by band's color changing.

Place ColorLinearRegSlope\_V2.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/4TesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

 Testing results for 2011 at USDCHF H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/fTesterGraphReport__5.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
