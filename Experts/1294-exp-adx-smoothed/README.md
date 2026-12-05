# Exp_ADX_Smoothed

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-21T11:46Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1294
- **Fichiers** : `exp_adx_smoothed.mq5`, `tradealgorithms.mqh`, `adx_smoothed.mq5`

> The trading system based on crossing of the DI+ and DI- lines of the ADX_Smoothed indicator

## Description

The trading system based on crossing of the DI+ and DI- lines of the [ADX\_Smoothed](/en/code/546) indicator. A signal to perform a deal is formed at bar closing if there is crossing of red and green lines of the indicator.

Place ADX\_Smoothed.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/186/eTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

Testing results for 2011 at XAUUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/186/oTesterGraphReport__1.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
