# Exp_XMA_Range_Channel

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-12-04T10:54Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14234
- **Fichiers** : `exp_xma_range_channel.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `xma_range_channel.mq5`

> Trading system based on the signals of the XMA_Range_Channel indicator.

## Description

Trading system based on the signals of the [XMA\_Range\_Channel](/en/code/14212) indicator. The signal is formed when a bar is closing if there is change in candlestick color from neutral to lime/green or pink/purple, i.e. if there is a breakthrough of the channel formed by the indicator lines.

This Expert Advisor requires the compiled indicator file XMA\_Range\_Channel.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/274/dTesterGraph__1.png "Fig. 1. Trade examples on the chart")

Fig. 1. Trade examples on the chart

Testing results for 2014 on USDJPY H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/274/yTesterGraphReport_en__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
