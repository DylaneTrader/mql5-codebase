# Exp_ADXCrossing

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-05-20T14:23Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/12830
- **Fichiers** : `exp_adxcrossing.mq5`, `TradeAlgorithms.mqh`, `adxcrossing.mq5`

> Trading system using the ADXCrossing indicator.

## Description

Trading system using the [ADXCrossing](/en/code/2160) indicator.

A trade decision is made when a colored indicator dot appears.

This Expert Advisor requires the compiled indicator file ADXCrossing.ex5 in order to run. Place it in <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/271/2TesterGraph__1.png "Fig. 1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 on USDJPY H1:

![Fig. 2. Testing results chart](https://c.mql5.com/18/271/aTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig.2. Testing results chart
