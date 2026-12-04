# Exp_TriXCandle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-12-04T08:45Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14107
- **Fichiers** : `exp_trixcandle.mq5`, `tradealgorithms.mqh`, `trixcandle.mq5`

> The Exp_TriXCandle Expert Advisor is based on the change of color of the TriXCandle indicator candles.

## Description

The Exp\_TriXCandle Expert Advisor is based on the change of color of the [TriXCandle](/en/code/14096) indicator candles. The signal is formed when a bar is closing if there is change in candle color.

This Expert Advisor requires the compiled indicator file TriXCandle.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Trade examples on the chart](https://c.mql5.com/18/274/pTesterGraph__3.png "Fig.1. Trade examples on the chart")

Fig.1. Trade examples on the chart

Testing results for 2014 at GBPJPY H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/274/wTesterGraphReport_en__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
