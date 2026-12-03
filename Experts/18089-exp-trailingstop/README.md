# Exp_TrailingStop

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-05-29T14:21Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18089
- **Fichiers** : `Exp_TrailingStop.mq5`

> The Expert Advisor moves trailing stops of all positions on the current symbol.

## Description

The Expert Advisor moves trailing stops of all positions on the current symbol.

**Expert Advisor input parameters**:

```
//+----------------------------------------------+
//| Expert Advisor input parameters              |
//+----------------------------------------------+
input uint   StopLoss_=1000;      //Stop Loss in points
input int    TralStart=1000;      //Trailing start in points
input uint   TralStep=200;        //Trailing step in points
input uint   Deviation_=10;       //Max. price deviation in points
```
