# RSI EA v2

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2019-01-02T14:31Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23152
- **Fichiers** : `RSI_EA_v2.mq5`

> RSI EA - trading based on overbought/oversold zones determined by the iRSI (Relative Strength Index, RSI) indicator.

## Description

This is a modification of the first [RSI EA](/en/code/17284) version. Time control has been added in this version (you can set a time interval within a day as well as with a transition though a day). Time control is configured using parameters **Use time control**, **Start hour** and **End hour.** Trailing stop has been added. Position opening functions have been extended. The Expert Advisor performs operation on every tick. The EA opens only one position at a time, therefore it is able to work both on hedging and netting accounts.

The Expert Advisor will buy when the RSI indicator enters the oversold zone, and will sell when RSI enters the overbought zone.

* OpenBUY, OpenSELL — now you can configure only buy, only sell or both directions.
* CloseBySignal — you should set Stop Loss or Take Profit if ClosebySignal = false.

An example of a buy signal:

![RSI EA Open Buy](https://c.mql5.com/18/290/RSI_EA_Open_Buy__1.png "RSI EA Open Buy")

An example of a sell signal:

![RSI EA Open Sell](https://c.mql5.com/18/290/RSI_EA_Open_Sell__1.png "RSI EA Open Sell")
