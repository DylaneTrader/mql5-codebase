# Exp_2pbIdealMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-11T15:10Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1158
- **Fichiers** : `exp_2pbidealma.mq5`, `tradealgorithms.mqh`, `2pbideal1ma.mq5`, `2pbideal3ma.mq5`

> The Exp_2pbIdealMA indicator is based on the crossing of two Moving Averages. A signal to perform a deal is formed at bar closing if there is crossing of a fast 2pbIdeal1MA Moving Average with a slow 2pbIdeal3MA Moving Average

## Description

The Exp\_2pbIdealMA indicator is based on the crossing of two Moving Averages. A signal to perform a deal is formed at bar closing if there is crossing of a fast  2pbIdeal1MA Moving Average with a slow 2pbIdeal3MA Moving Average. The upward breakthrough of the slow Moving Average by the fast Moving Average serves as a signal for a buy. The downward breakthrough serves as a signal for a sell.

Place 2pbIdeal1MA.ex5 and 2pbIdeal3MA.ex5 complied files to the terminal\_data\_folder\MQL5\Indicator.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/kTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

 Testing results for 2011 at USDCHF H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/7TesterGraphReport__3.png "Fig. 2. Charts of testing results")

**Fig. 2. Charts of testing results**
