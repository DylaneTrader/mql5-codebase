# Exp_AFL_WinnerV2

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-18T09:25Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16359
- **Fichiers** : `Exp_AFL_WinnerV2.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `AFL_WinnerV2.mq5`

> The Exp_AFL_WinnerV2 Expert Advisor that uses the AFL_WinnerV2 indicator.

## Description

The Exp\_AFL\_WinnerV2 Expert Advisor that uses the [AFL\_WinnerV2](/en/code/16145) indicator. The position opening signal is formed when a bar is closing if there is breakout of the overbought/oversold level of the indicator. The position closing signal is the change of the indicator color against the trend for the opened position.

This Expert Advisor requires the compiled indicator file AFL\_WinnerV2.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig1. Examples of deals on the chart](https://c.mql5.com/18/192/oTesterGraph__1.png "Fig1. Examples of deals on the chart")

Fig1. Examples of deals on the chart

Testing results for 2015 on EURJPY H8:

![Fig.2. Chart of testing results](https://c.mql5.com/18/192/iTesterGraphReport__5.png "Fig.2. Chart of testing results")

Fig.2. Chart of testing results
