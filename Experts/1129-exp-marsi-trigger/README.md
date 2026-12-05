# Exp_MaRsi-Trigger

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-10T09:36Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1129
- **Fichiers** : `exp_marsi-trigger.mq5`, `tradealgorithms.mqh`, `colormarsi-trigger.mq5`, `marsi-trigger.mq5`

> The trading system based on the signals taken from the MaRsi-Trigger trend indicator

## Description

The Exp\_MaRsi-Trigger Expert Advisor realized the trading system based on the [MaRsi-Trigger](/en/code/1126) indicator of three states of the market. The signal is formed when a bar is closing if there is change in trend direction fixed by the indicator. In order to get trading signals to speed the work of the Expert Advisor, the MaRsi-Trigger indicator is not used in the Expert Advisor itself. For these purposes the code is implemented on the basis of the initial technical indicators and the ColorMaRsi-Trigger indicator is activated only for visualization when testing the trading system.

![Fig. 1. The instances of history of deals in the chart.](https://c.mql5.com/18/258/iTesterGraph__1.png "Fig. 1. The instances of history of deals in the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at USDCHF H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/xTesterGraphReport__1.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
