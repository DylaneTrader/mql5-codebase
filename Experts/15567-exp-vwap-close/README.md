# Exp_VWAP_Close

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-06-30T12:55Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15567
- **Fichiers** : `Exp_VWAP_Close.mq5`, `TradeAlgorithms.mqh`, `VWAP_Close.mq5`

> Exp_VWAP_Close is based on VWAP_Close moving average change of direction.

## Description

Exp\_VWAP\_Close is based on [VWAP\_Close](/en/code/15535) moving average change of direction. The signal is formed when a bar is closing if there is change of direction of the indicator.

The Expert Advisor uses the compiled indicator file VWAP\_Close.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of trades on the chart](https://c.mql5.com/18/276/3TesterGraph__3.png "Fig.1. Examples of trades on the chart")

Fig.1. Examples of trades on the chart

Testing results for 2014 at EURUSD H8:

![Fig.2. Charts of testing results](https://c.mql5.com/18/276/2TesterGraphReport__3.png "Fig.2. Charts of testing results")

Fig.2. Charts of testing results
