# Exp_LinearRegSlope_V1

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-11-03T08:26Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/14009
- **Fichiers** : `Exp_LinearRegSlope_V1.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `LinearRegSlope_V1.mq5`

> The Exp_LinearRegSlope_V1 Expert Advisor enters the market when the LinearRegSlope_V1 indicator cloud changes its color.

## Description

The Exp\_LinearRegSlope\_V1 Expert Advisor enters the market when the [LinearRegSlope\_V1](/en/code/593) indicator cloud changes its color. The signal is formed when a bar is closing if the oscillator has crossed its signal line.

This Expert Advisor requires the compiled indicator file LinearRegSlope\_V1.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/274/pTesterGraph__2.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 at USDJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/274/mTesterGraphReport_en__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
