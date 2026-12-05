# Exp_AML

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-21T12:35Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1295
- **Fichiers** : `exp_aml.mq5`, `tradealgorithms.mqh`, `coloraml.mq5`

> Trading system using the AML trend Moving Average

## Description

Trade system using the [AML](/en/code/1026) trend Moving Average. A signal to perform a deal is formed at bar closing if there is change in line direction maintaining change of its color.

Place ColorAML.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/8TesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at XAUUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/oTesterGraphReport__3.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
