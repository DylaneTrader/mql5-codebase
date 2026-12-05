# Exp_TMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-23T15:54Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1456
- **Fichiers** : `exp_tma.mq5`, `tradealgorithms.mqh`, `tma.mq5`

> The breakthrough trading system based on the signals of the TMA indicator

## Description

The breakthrough trading system based on the signals of the [TMA](/en/code/1450) indicator. A signal to perform a deal is formed at bar closing when there is breakthrough on the channel created by two TMA Moving Averages separated in a distance from the TMA Moving Average in a distance in points determined by the input parameter of the UpLevel (long breakthrough level in points) and DnLevel (short breakthrough level in points) Expert Advisor.

Place TMA.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/mTesterGraph__5.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at USDCHF H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/yTesterGraphReport__1.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
