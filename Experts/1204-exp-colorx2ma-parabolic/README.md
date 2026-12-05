# Exp_ColorX2MA-Parabolic

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-12T12:18Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1204
- **Fichiers** : `exp_colorx2ma-parabolic.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorx2ma-parabolic.mq5`

> Trading system based on the signals of the parabolic that uses Moving Average values as an input time series.

## Description

Trading system based on the signals of the smoothed parabolic [ColorX2MA-Parabolic](/en/code/1192) that uses the [X2MA](/en/code/465) Moving Average values as an input time series. A signal to perform a deal is formed at bar closing if a big, color point appears.

Place ColorX2MA-Parabolic.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/hTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at USDCHF H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/0TesterGraphReport__1.png "Fig. 2. Charts of testing results")

Fig. 2. Chart of testing results
