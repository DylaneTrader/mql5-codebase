# Exp_AMkA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-03T09:50Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1064
- **Fichiers** : `Exp_AMkA.mq5`, `TradeAlgorithms.mqh`, `AMkA.mq5`

> The Expert Advisor based on the AMkA indicator

## Description

The Expert Advisor Exp\_AMkA based on signals of the [AMkA](/en/code/387) indicator. The signal is formed when a bar is closing if there is a new colored point and the last, the previous and colored points were of a different color.

Place AMkA.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/257/4TesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals on the chart.

Testing results for 2011 at NZDUSD H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/257/iTesterGraphReport__1.png "Fig. 2. Charts of testing results")

Fig. 2. Charts of testing results
