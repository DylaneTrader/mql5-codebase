# Exp_Stochastic_Chaikins_Volatility

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-05-29T14:10Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18040
- **Fichiers** : `Exp_Stochastic_Chaikins_Volatility.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `Stochastic_Chaikins_Volatility.mq5`

> The Exp_Stochastic_Chaikins_Volatility Expert Advisor based on the Stochastic_Chaikins_Volatility indicator color change.

## Description

The Exp\_Stochastic\_Chaikins\_Volatility Expert Advisor is based on the [Stochastic\_Chaikins\_Volatility](/en/code/18004 "Stochastic_Chaikins_Volatility - indicator for MetaTrader 5") indicator color change. The signal is formed when a bar is closing if there is change in cloud color of the indicator.

The Expert Advisor uses the compiled indicator file Stochastic\_Chaikins\_Volatility.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578 "TradeAlgorithms - Library for MetaTrader 5").

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig1. Examples of deals on the chart](https://c.mql5.com/18/281/3TesterGraph__1.png "Fig1. Examples of deals on the chart")

Fig1. Examples of deals on the chart

Testing results for 2015 at EURUSD H12:

![Fig.2. Chart of testing results](https://c.mql5.com/18/281/1TesterGraphReport__1.png "Fig.2. Chart of testing results")

Fig.2. Chart of testing results
