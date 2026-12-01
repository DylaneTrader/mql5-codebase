# Renko Level EA

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2018-07-09T11:04Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20984
- **Fichiers** : `Renko_Level_EA.mq5`, `Renko_Level.mq5`

> An Expert Advisor based on indicator Renko Level

## Description

The EA uses indicator [Renko Level](/en/code/18245) (the indicator must be in the MQL5\Indicators\MyInd\ folder)

![Renko level indicator](https://c.mql5.com/18/285/Renko_level_indicator__1.png "Renko level indicator")

### Inputs

* Lots (or "Lots">0 and "Risk"==0 or "Lots"==0 and "Risk">0) - constant lot size
* Risk (or "Lots">0 and "Risk"==0 or "Lots"==0 and "Risk">0) - lot size is calculated dynamically
* Size of block - "block" size
* Reverse - flagging the reverse of signals for opening positions
* Increase - flagging to incrase the positions
* magic number - the unique EA identifier

An example for AUDUSD,M1:

![](https://c.mql5.com/18/285/2018-06-05_10h47_15__1.png)

![](https://c.mql5.com/18/285/2018-06-05_10h51_41__1.png)
