# RSI EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T10:00Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17284
- **Fichiers** : `RSI_EA.mq5`

> RSI EA - trading based on overbought/oversold zones determined by the iRSI (Relative Strength Index, RSI) indicator.

## Description

RSI EA — trading based on overbought/oversold zones determined by the iRSI (Relative Strength Index, RSI) indicator.

**Author of the idea** is [Siti Latifah](/en/users/dxerof "Siti Latifah (DXerof)"), **author of the MQL5 code** is [barabashkakvn](/en/users/barabashkakvn).   

The Expert Advisor will buy when the RSI indicator enters the oversold zone, and will sell when RSI enters the overbought zone.

* OpenBUY, OpenSELL — now you can configure only buy, only sell or both directions.
* CloseBySignal — you should set Stop Loss or Take Profit if ClosebySignal = false.

An example of a buy signal:

![RSI EA Open Buy](https://c.mql5.com/18/280/RSI_EA_Open_Buy__1.png "RSI EA Open Buy")

An example of a sell signal:

![RSI EA Open Sell](https://c.mql5.com/18/280/RSI_EA_Open_Sell__1.png "RSI EA Open Sell")
