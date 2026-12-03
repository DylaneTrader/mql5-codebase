# Exp_TimesDirection

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:58Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16811
- **Fichiers** : `Exp_TimesDirection.mq5`, `TradeAlgorithms.mqh`

> The Expert Advisor opens and closes positions at the predefined moments in time.

## Description

The Expert Advisor opens and closes positions at the predefined moments in time.

EA inputs:

//+-------------------------------------------------+  
 //| Input parameters of the EA indicator            |  
 //+-------------------------------------------------+  
 input double MM=0.1; //Share of a deposit in a deal  
 input MarginMode MMMode=LOT; //lot value detection method  
 input int StopLoss\_=1000; //stop loss in points  
 input int TakeProfit\_=2000; //take profit in points  
 input int Deviation\_=10; //max price deviation in points  
 input TradeMode Trade=ENUM\_SELL; //Trade direction  
 input datetime OpenTime=D'1970.01.01 00:00'; //Position open time  
 input datetime CloseTime=D'3000.01.01 00:00'; //Position close time  
 input uint TradeInterval =60; //Trading interval in seconds (time accuracy for a trade)  
 //+-------------------------------------------------+

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer nonzero spread and the option of setting Stop Loss and Take Profit together with position opening. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).
