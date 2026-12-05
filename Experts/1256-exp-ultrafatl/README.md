# Exp_UltraFatl

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-19T13:06Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1256
- **Fichiers** : `exp_ultrafatl.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `ultrafatl.mq5`

> The Expert Advisor using the UltraFatl oscillator.

## Description

Trading system using the [UltraFatl](/en/code/788) oscillator. A signal to perform a deal is formed at bar closing when the bar changes colors from many red or green color variancies. Exit from the deals is performed either by a pending order, or by changing color of the bar indicator.

Place UltraFatl.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/fTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at USDCHF H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/dTesterGraphReport__5.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
