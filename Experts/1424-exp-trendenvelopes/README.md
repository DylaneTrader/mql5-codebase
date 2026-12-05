# Exp_TrendEnvelopes

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-18T13:00Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1424
- **Fichiers** : `exp_trendenvelopes.mq5`, `tradealgorithms.mqh`, `trendenvelopes.mq5`

> The Expert Advisor drawn on the basis of the TrendEnvelopes semaphore, signal indicator

## Description

The Expert Advisor drawn on the basis of the [TrendEnvelopes](/en/code/1394) semaphore, signal indicator. A signal to perform a deal is formed at bar closing when a color point of the corresponding color appears.

Place TrendEnvelopes.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/259/zTesterGraph__2.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at USDCHFH4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/259/qTesterGraphReport__4.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
