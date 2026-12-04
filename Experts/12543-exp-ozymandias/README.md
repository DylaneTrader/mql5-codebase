# Exp_Ozymandias

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-04-10T14:13Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/12543
- **Fichiers** : `exp_ozymandias.mq5`, `TradeAlgorithms.mqh`, `ozymandias.mq5`

> Trading system using the Ozymandias indicator.

## Description

A trading system using the [Ozymandias](/en/code/12542) indicator.

A trade decision is made when the middle line of the indicator changes its color.

This Expert Advisor requires the compiled file Ozymandias.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at link: [TradeAlgorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/191/Exp_Ozymandias_Trades__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2014 at GBPJPY H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/191/5TesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
