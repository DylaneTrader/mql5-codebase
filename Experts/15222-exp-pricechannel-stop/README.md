# Exp_PriceChannel_Stop

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-04-14T10:02Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15222
- **Fichiers** : `exp_pricechannel_stop.mq5`, `TradeAlgorithms.mqh`, `PriceChannel_Stop.mq5`

> A trading system based on the signals of the PriceChannel_Stop indicator.

## Description

A trading system based on the signals of the [PriceChannel\_Stop](/en/code/417) indicator. A signal is formed at the close of a bar if a color point indicating trend change has appeared.

The Expert Advisor uses the compiled indicator file PriceChannel\_Stop.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with the brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/276/9TesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 at EURUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/276/pTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
