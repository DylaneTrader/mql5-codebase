# Exp_Zonal_Trading

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-26T09:09Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16993
- **Fichiers** : `Exp_Zonal_Trading.mq5`, `TradeAlgorithms.mqh`, `AC_HTF.mq5`, `AO_HTF.mq5`

> The Expert Advisor which uses the AO and AC indicators in its operation, which were proposed by the Bill Williams.

## Description

**Real author:** Relaysim Comp.

The Expert Advisor which uses the AO and AC indicators in its operation, which were proposed by the Bill Williams.

The EA buys at green AO and AC, sells at red AO and AC. The market exit is performed when any of the indicators changes its color.

The signal is formed when a bar is closing.

The AO\_HTF and AC\_HTF indicators in the EA are intended only for a more convenient visualization of trends in the strategy tester, in other operation modes they are inactive.

Place AO\_HTF.ex5 and AC\_HTF.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

Originally this EA has been written in MQL4 and was first published in the [Code Base](/en/code/14512) on 25.12.2015.

![Fig. 1. Examples of deals on the chart](https://c.mql5.com/18/279/6TesterGraph__3.png "Fig. 1. Examples of deals on the chart")

Fig. 1. Examples of deals on the chart

Testing results for 2015 at EURUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/279/cTesterGraphReport__3.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
