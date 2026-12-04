# Exp_FatlSatlOsma

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-04-10T16:11Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/12579
- **Fichiers** : `exp_fatlsatlosma.mq5`, `SmoothAlgorithms.mqh`, `fatlsatlosma.mq5`

> This trading system uses the FatlSatlOsma non-normalized oscillator.

## Description

This trading system uses the [FatlSatlOsma](/en/code/12575) non-normalized indicator.

A trade decision is made when the FatlSatlOsma oscillator changes direction.

This Expert Advisor requires the compiled indicator file FatlSatlOsma.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at [https://www.mql5.com/en/code/1578](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/191/Exp_FatlSatlOsma_deals__1.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2014 at USDJPY H12:

![Fig. 2. Testing results chart](https://c.mql5.com/18/191/rTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
