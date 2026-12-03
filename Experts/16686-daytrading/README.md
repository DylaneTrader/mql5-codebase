# DayTrading

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T16:49Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16686
- **Fichiers** : `DayTrading.mq5`

> The extensive use of standard library classes and the uniform code for data acquisition from iMACD, iStochastic, iSAR and iMomentum indicators.

## Description

Real author:

Author of the idea — [Collector](/en/users/collector "Collector (Collector)"), author of the MQL5 code — [barabashkakvn](/en/users/barabashkakvn/news).

The Expert Advisor widely uses the following standard library classes:

[CPositionInfo](/en/docs/standardlibrary/tradeclasses/cpositioninfo), [CTrade](/en/docs/standardlibrary/tradeclasses/ctrade), [CSymbolInfo](/en/docs/standardlibrary/tradeclasses/csymbolinfo) and [CAccountInfo](/en/docs/standardlibrary/tradeclasses/caccountinfo). The uniform code for data acquisition from iMACD, iStochastic, iSAR and iMomentum indicators is used as well.

DayTrading EA should be used on M5 charts with the default settings. Do not set a stop loss level.

Test results (initial deposit 10 000, EURUSD, from 2016.01.01 to 2016.10.24):

![DayTrading](https://c.mql5.com/18/278/2016-10-26_17h04_04__1.png "DayTrading")
