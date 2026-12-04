# Exp_LSMA_Angle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-11-03T08:38Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14046
- **Fichiers** : `Exp_LSMA_Angle.mq5`, `TradeAlgorithms.mqh`, `LSMA_Angle.mq5`

> The Exp_LSMA_Angle Expert Advisor is based on the LSMA_Angle histogram breakthrough of the overbought and oversold levels

## Description

The Exp\_LSMA\_Angle Expert Advisor is based on the [LSMA\_Angle](/en/code/2174) histogram breakthrough of the overbought and oversold levels. The position opening signal is formed at th ebar closing time if there is a breakthrough of the levels. The position closing signal is formed at the bar closing time if there is a breakthrough of the zero level.

This Expert Advisor requires the compiled indicator file LSMA\_Angle.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/274/0TesterGraph__1.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 at USDJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/274/zTesterGraphReport_en__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
