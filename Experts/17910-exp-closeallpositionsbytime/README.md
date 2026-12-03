# Exp_CloseAllPositionsByTime

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-05-29T13:49Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17910
- **Fichiers** : `Exp_CloseAllPositionsByTime.mq5`

> The Expert Advisor closes all positions opened on the account, if the current server time has exceeded the time limit specified in the input variables.

## Description

The Expert Advisor closes all positions opened on the account, if the current server time has exceeded the time limit specified in the input variables.

```
//+----------------------------------------------+
//| Expert Advisor input parameters              |
//+----------------------------------------------+
input datetime StopTime=D'2030.01.01 23:59';   //Position closing time
input uint    Deviation_=20;                   //max price deviation in points
```
