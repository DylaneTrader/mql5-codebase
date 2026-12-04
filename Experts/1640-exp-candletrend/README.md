# Exp_CandleTrend

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-04-16T06:51Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1640
- **Fichiers** : `exp_candletrend.mq5`, `tradealgorithms.mqh`

> The simplest non-indicator based trading system that defines the moments of entry by presence of single directed candlesticks

## Description

The simplest non-indicator based trading system that defines the moments of entry by presence of single directed candlesticks. Signals to open positions occur when there is a sequence of simultaneously growing or falling candlesticks. The number of these candlesticks is defined by the Expert Advisor input parameter.

```
input uint CandleTrendTotal=3; //number of candlesticks in one direction
```

It should be considered that TradeAlgorithms.mqh library file is designed to use Expert Advisors by brokers who offer **nonzero spread** and ability to set Stop Loss and Take Profit **simultaneously opening** a position. Other variants of this library can be downloaded from [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals in the chart.](https://c.mql5.com/18/259/iTesterGraph__3.png "Fig. 1. The instances of history of deals in the chart.")

**Fig. 1. The instances of history of deals in the chart.**

 Testing results for 2011 at XAUUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/2TesterGraphReport__1.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
