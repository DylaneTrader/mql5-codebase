# Exp_MAOscillatorHist

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-04-14T07:52Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14965
- **Fichiers** : `exp_maoscillatorhist.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `maoscillatorhist.mq5`

> A trading system based on the signals of the MAOscillatorHist indicator.

## Description

A trading system based on the signals of the [MAOscillatorHist](/en/code/14904) indicator. A signal to perform a deal is formed at bar closing if the histogram changes the direction.

The Expert Advisor uses the compiled indicator file MAOscillatorHist.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with the brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/275/cTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 on AUDUSD H12:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/275/lTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
