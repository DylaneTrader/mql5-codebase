# Exp_Extremum

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-14T14:15Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1235
- **Fichiers** : `exp_extremum.mq5`, `tradealgorithms.mqh`, `extremum.mq5`

> Trading system using the Extremum indicator

## Description

Trading system using the Extremum indicator. A signal to perform a deal is formed at bar closing when the bar of the histogram changes from green to red color or vice versa. Exit from the deals is performed either by a pending order, or if the histogram bar color is opposite to that of the open position.

Place Extremum.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/pTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

 Testing results for 2011 at USDCHF H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/zTesterGraphReport__1.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
