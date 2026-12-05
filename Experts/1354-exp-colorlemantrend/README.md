# Exp_ColorLeManTrend

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-27T11:56Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1354
- **Fichiers** : `exp_colorlemantrend.mq5`, `tradealgorithms.mqh`, `colorlemantrend.mq5`

> The Exp_ColorLeManTrend trading system is based on changes of the trend direction displayed by the ColorLeManTrend indicator

## Description

The Exp\_ColorLeManTrend trading system is based on changes of the trend direction displayed by the [ColorLeManTrend](/en/code/563) indicator. The signal is formed when a bar is closing if there is change in cloud color of the indicator.

Place ColorLeManTrend.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/tTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

 Testing results for 2011 at EURAUD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/jTesterGraphReport__1.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
