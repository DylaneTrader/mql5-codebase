# Exp_BullsBearsEyes

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-06T07:53Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1103
- **Fichiers** : `exp_bullsbearseyes.mq5`, `tradealgorithms.mqh`, `bullsbearseyes.mq5`, `colorbullsbearseyes.mq5`

> The trading system based on the signals taken from the ColorBullsBearsEyes oscillator

## Description

The Expert Advisor Exp\_BullsBearsEyes based on signal entry taken from the ColorBullsBearsEyes indicator. A signal to perform a deal is formed at bar closing when the average line of the indicator breakthroughs, histogram direction or signal line change and also overbought/oversold zones or the exit from the boundaries of these zones breakthrough (depending on the options selected in the input parameter Mode).

The ColorBullsBearsEyes indicator was assembled especially for using in the Expert Advisor and to this end all signal entry determine algorithms were placed in this indicator for a maximum simplicity of the Expert Advisor code. Trade signals themselves formed by the indicator are placed in the SignBuffer[] indicator buffer under a second number. The ColorBullsBearsEyes indicator is a modification of the [BullsBearsEyes](/en/code/776) indicator.

Place the ColorBullsBearsEyes.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/cTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at USDCHF H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/4TesterGraphReport__3.png "Fig. 2. Charts of testing results")

**Fig. 2. Chart of testing results**
