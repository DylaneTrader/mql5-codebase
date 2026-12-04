# Exp_FiboCandles

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-04-14T09:50Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15189
- **Fichiers** : `exp_fibocandles.mq5`, `tradealgorithms.mqh`, `fibocandles.mq5`

> A trading system based on the signals of the FiboCandles indicator.

## Description

A trading system based on the signals of the [FiboCandles](/ru/code/682) indicator. A signal to perform a deal is formed at the close of a bar if the color of the indicator candlesticks changes from pink to green or vice versa.

The Expert Advisor uses the compiled indicator file FiboCandles.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with the brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/276/sTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 at EURUSD H12:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/276/oTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
