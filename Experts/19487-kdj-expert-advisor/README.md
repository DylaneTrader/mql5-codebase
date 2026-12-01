# KDJ Expert Advisor

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T09:54Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19487
- **Fichiers** : `KDJ_Expert_Advisor.mq5`, `KDJ_Indicator.mq5`

> An Expert Advisor based on "KDJ Indicator"

## Description

**The author of the idea**: [yyy999](/en/users/yyy9991 "yyy999 (yyy9991)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

Warning! In order to provide conditions for the EA operation, you should add the compiled [KDJ Indicator](/en/code/19476 "KDJ Indicator - indicator for MetaTrader 5") file to [data folder]\MQL5\Indicators

### Input Parameters

* **KDJ: M1** - the M1 parameter of the KDJ Indicator;
* **KDJ: M2** - the M2 parameter of the KDJ Indicator;
* **KDJ: M2** - the KdjPeriod parameter of the KDJ Indicator;
* **Lots** - position volume;
* **Stop Loss**
* **Take Profit**
* **Risk** - percentage of risk per trade based on the free margin.

It is recommended to launch the EA on the H1 timeframe and higher.

Example of operation on EURUSD,H1:

![KDJ Expert Advisor](https://c.mql5.com/18/282/2017-11-24_12h24_13__1.png "KDJ Expert Advisor")
