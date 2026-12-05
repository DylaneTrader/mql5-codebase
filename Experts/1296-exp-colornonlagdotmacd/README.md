# Exp_ColorNonLagDotMACD

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-21T12:35Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1296
- **Fichiers** : `exp_colornonlagdotmacd.mq5`, `tradealgorithms.mqh`, `colornonlagdotmacd.mq5`, `nonlagdot.mq5`

> The Exp_ColorNonLagDotMACD Expert Advisor drawn on the basis of the signals taken from the ColorNonLagDotMACD histogram

## Description

The Exp\_ColorNonLagDotMACD Expert Advisor drawn on the basis of the signals taken from the ColorNonLagDotMACD histogram. A signal to perform a deal is formed at bar closing when there is breakthrough in RMACD histogram of a zero level or the direction of the histogram or a signal line changes and when there is also breakthrough in signal line of the histogram (depending on the options selected in the input parameter Mode).

Place ColorNonLagDotMACD.ex5 and NonLagDot.ex5 compiled files to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/uTesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

**Fig. 1. The instances of history of deals in the chart.**

 Testing results for 2011 at USDCHF H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/sTesterGraphReport__3.png "Fig. 2. Chart of testing results")

**Fig. 2. Chart of testing results**
