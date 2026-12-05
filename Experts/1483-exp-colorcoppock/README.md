# Exp_ColorCoppock

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-28T10:29Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1483
- **Fichiers** : `exp_colorcoppock.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorcoppock.mq5`

> The trade system using the ColorCoppock oscillator.

## Description

The Expert Advisor based on the change of the [ColorCoppock](/en/code/1442) oscillator direction. The signal is formed when a bar is closing if there is change of direction of the indicator.

Place ColorCoppock.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals in the chart.](https://c.mql5.com/18/259/rTesterGraph__1.png "Fig. 1. The instances of history of deals in the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at USDCHFH4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/jTesterGraphReport__7.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
