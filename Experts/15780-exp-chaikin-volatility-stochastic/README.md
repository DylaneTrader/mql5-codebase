# Exp_Chaikin_Volatility_Stochastic

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-07-20T14:35Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15780
- **Fichiers** : `Exp_Chaikin_Volatility_Stochastic.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `Chaikin_Volatility_Stochastic.mq5`

> The Exp_Chaikin_Volatility_Stochastic Expert Advisor is based on the Chaikin_Volatility_Stochastic indicator color change.

## Description

The Exp\_Chaikin\_Volatility\_Stochastic Expert Advisor is based on the [Chaikin\_Volatility\_Stochastic](/en/code/15772) indicator color change. The signal is formed when a bar is closing if there is change in cloud color of the indicator. This Expert Advisor requires the compiled indicator file Chaikin\_Volatility\_Stochastic.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. The instances of history of deals on the chart.](https://c.mql5.com/18/277/qTesterGraph__1.png "Fig.1. The instances of history of deals on the chart.")

Fig.1. The instances of history of deals on the chart.

Testing results for 2015 at GBPUSD H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/277/dTesterGraphReport__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
