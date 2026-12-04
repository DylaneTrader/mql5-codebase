# Exp_SlopeDirectionLine

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-01-21T13:04Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/11254
- **Fichiers** : `exp_slopedirectionline.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `slopedirectionline.mq5`

> The Exp_SlopeDirectionLine EA is based on the signals of the SlopeDirectionLine trend indicator.

## Description

The Exp\_SlopeDirectionLine EA is based on the signals of the [SlopeDirectionLine](/en/code/1489) trend indicator.

The trade signal is formed when a bar is closing if there is change in line color of the indicator.

For a correct operation of the EA, place the compiled indicator file SlopeDirectionLine.ex5 to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **while opening the position**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1 The instances of history of deals on the chart.](https://c.mql5.com/18/270/aTesterGraph__1.png "Fig. 1 The instances of history of deals on the chart.")

Fig. 1 The instances of history of deals on the chart.

Testing results for 2013 at USDJPY H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/270/mTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
