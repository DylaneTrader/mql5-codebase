# Exp_Oracle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-12T10:57Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1179
- **Fichiers** : `exp_oracle.mq5`, `tradealgorithms.mqh`, `oracle.mq5`

> The Expert Advisor is drawn on the Oracle redrawing indicator

## Description

The Exp\_Oracle Expert Advisor is drawn on the basis of signals taken from the [Oracle](/en/code/1178) redrawing indicator. A signal to perform a deal is formed at bar closing if a zero level of the signal line of the indicator breakthroughs or the signal line changes the direction and also if there is crossing of the signal line and indicator (depending on the options selected in the input parameter Mode).

Place Oracle.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests. It should be noted that since the Oracle indicator redraws, the final chart obtained after testing the Expert Advisor, the deals and changes on the indicator lines will not match!

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/6TesterGraph__7.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at UDSCHF H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/8TesterGraphReport__1.png "Fig. 2. Charts of testing results")

**Fig. 2. Charts of testing results**
