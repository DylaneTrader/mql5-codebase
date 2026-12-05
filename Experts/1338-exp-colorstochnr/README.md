# Exp_ColorStochNR

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-26T10:30Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1338
- **Fichiers** : `exp_colorstochnr.mq5`, `tradealgorithms.mqh`, `colorstochnr.mq5`

> Trading system based on the signals taken from the ColorStochNR oscillator

## Description

The Exp\_ColorStochNR trading system based on the signals taken from the [ColorStochNR](/en/code/1254) oscillator. A signal to perform a deal is formed at bar closing when a trading signal forms (depending on the options selected in the input parameter Mode).

The algorithm varieties to generate trading signals:

1. Breakthrough of the level 50 by the oscillator;
2. Change of the oscillator direction;
3. Change of the signal line direction;
4. Breakthrough of the oscillator signal line;
5. Breakthrough of the level 50 by the signal line.

Place the ColorStochNR.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/zTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

 Testing results for 2011 at AUDUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/qTesterGraphReport__3.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
