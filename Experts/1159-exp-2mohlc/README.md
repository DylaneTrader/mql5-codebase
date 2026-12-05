# Exp_2MoHLC

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-12T10:03Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1159
- **Fichiers** : `exp_2mohlc.mq5`, `tradealgorithms.mqh`, `2mohlc_.mq5`

> The Exp_2MoHLC based on the signals taken from the 2MoHLC_ indicator

## Description

The Exp\_2MoHLC based on the signals taken from the [2MoHLC](/en/code/1153) indicator. A signal to perform a deal is formed at bar closing if the zero level breakthroughs or the cloud color changes or the cloud price breakthroughs (depending on Mode input parameter value of the Expert Advisor).

Place 2MoHLC\_.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/aTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at USDCHF H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/oTesterGraphReport__1.png "Fig. 2. Charts of testing results")

**Fig. 2. Charts of testing results**
