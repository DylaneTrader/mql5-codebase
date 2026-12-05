# Exp_VortexIndicator

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-14T14:15Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1234
- **Fichiers** : `exp_vortexindicator.mq5`, `tradealgorithms.mqh`, `vortexindicator.mq5`

> The Expert Advisor with the VortexIndicator indicator

## Description

Trading system using the VortexIndicator indicator. A signal to perform a deal is formed at bar closing when the cloud color changes. Exit from the deals is performed either by a pending order, or if the cloud is of the opposite color to that of the open position.

Place VortexIndicator.ex5 compiled file to the terminal\_data-folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

### Image:

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/aTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at USDCHF H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/iTesterGraphReport__5.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
