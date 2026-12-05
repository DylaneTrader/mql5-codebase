# Exp_Arrows_Curves

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-05T10:47Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1097
- **Fichiers** : `exp_arrows_curves.mq5`, `tradealgorithms.mqh`, `arrows_curves.mq5`

> The trading system based on the signals taken from the Arrows_Curves indicator

## Description

The Expert Advisor Exp\_Arrows\_Curves based on signals of the [Arrows\_Curves](/en/code/414) indicator. The signal is formed when a bar is closing if there is a new, color point or a cross. Color dots are signals for position opening and closing, while color crosses serves as signals only for position closing.

Place Arrows\_Curves.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/cTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals on the chart.**

Testing results for 2011 at USDCHF H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/dTesterGraphReport__3.png "Fig. 2. Charts of testing results")

**Fig. 2. Charts of testing results**
