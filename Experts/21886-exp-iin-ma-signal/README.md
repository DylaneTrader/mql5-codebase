# Exp_Iin_MA_Signal

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-10-25T16:17Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21886
- **Fichiers** : `Exp_Iin_MA_Signal.mq5`, `TradeAlgorithms.mqh`, `Iin_MA_Signal.mq5`

> The trading system based on Iin_MA_Signal indicator signals

## Description

A trading system based on the signals of the [Iin\_MA\_Signal](/en/code/497) indicator. A signal is formed at the close of a bar if a color icon of the indicator has appeared.

For the generated EA to operate correctly, the compiled **Iin\_MA\_Signal.ex5** indicator file should be available in the **<terminal\_data\_directory>\MQL5\Indicators** folder.

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/287/aTesterGraph__3.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for USDJPY H4 over the year 2017:

![Fig. 2. Test results chart](https://c.mql5.com/18/287/mTesterGraphReport__1.png "Fig. 2. Test results chart")

Fig. 2. Test results chart
