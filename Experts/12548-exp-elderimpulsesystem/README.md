# Exp_ElderImpulseSystem

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-04-10T14:16Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/12548
- **Fichiers** : `exp_elderimpulsesystem.mq5`, `TradeAlgorithms.mqh`, `elderimpulsesystem.mq5`

> Trade system using the Elder Impulse System indicator.

## Description

A trading system using the [Elder Impulse System](/en/code/685) indicator.

A trade decision is made when the indicator candlesticks change their color. Red color is a signal to sell, green color is a signal to buy.

This Expert Advisor requires the compiled indicator file ElderImpulseSystem.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at link [TradeAlgorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/271/Exp_ElderImpulseSystem_Expert_Advisor_MetaTrader5__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2014 at USDJPY H4:

![Fig. 2. Testing results chart](https://c.mql5.com/18/271/dTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
