# Exp_XMA_Range_Bands

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-21T11:45Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1278
- **Fichiers** : `exp_xma_range_bands.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `xma_range_bands.mq5`

> The breakthrough system using the XMA_Range_Bands indicator.

## Description

Trading system using the [XMA\_Range\_Bands](/en/code/1273) indicator of the universal Keltner channel. A signal to perform a deal is formed at bar closing, when the price is inside of the channel boundary.

Place XMA\_Range\_Bands.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/lTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2011 at NZDUSD

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/vTesterGraphReport__3.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
