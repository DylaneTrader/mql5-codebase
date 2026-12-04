# Exp_Laguerre_ADX

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-11-03T08:14Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13997
- **Fichiers** : `Exp_Laguerre_ADX.mq5`, `TradeAlgorithms.mqh`, `Laguerre_ADX.mq5`

> The Exp_Laguerre_ADX Expert Advisor is based on the Laguerre_ADX indicator color change.

## Description

The Exp\_Laguerre\_ADX Expert Advisor is based on the [Laguerre\_ADX](/en/code/13991) indicator color change. A signal to perform a deal is formed at bar closing when the cloud color of the indicator changes.

This Expert Advisor requires the compiled indicator file Laguerre\_ADX.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/274/lTesterGraph__1.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 at USDJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/274/4TesterGraphReport_en__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
