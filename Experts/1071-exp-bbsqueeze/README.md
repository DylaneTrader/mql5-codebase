# Exp_BBSqueeze

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-11-22T08:41Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1071
- **Fichiers** : `exp_bbsqueeze.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `bbsqueeze.mq5`

> The trading system based on the signals obtained from the BBSqueeze signal indicator.

## Description

The Exp\_BBSqueeze Expert Advisor is based on the signals obtained from the [BBSqueeze](/en/code/745) signal indicator. A signal for a transaction forms when a bar is closing, if there is a change in the indicator histogram color.

Proper operation of the generated Expert Advisor requires the compiled indicator file BBSqueeze.ex5 to be placed in terminal\_data\_directory\MQL5\Indicators.

Tests shown below were run using the default input parameters of the Expert Advisor. Stop Loss and Take Profit were not used during the tests.

![Fig. 1. Examples of deals on a chart](https://c.mql5.com/18/258/kTesterGraph__1.png "Fig. 1. Examples of deals on a chart")

Fig. 1. Examples of transactions in the chart

Testing results for USDCHF H4 over 2011:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/258/kTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Testing results chart
