# Modified Moving Averages

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-18T12:36Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20847
- **Fichiers** : `Modified_Moving_Averages.mq5`

> A slightly modified EA from the standard delivery: MQL5\Experts\Examples\Moving Average\Moving Average

## Description

**Idea by**: [Gatis](/en/users/gatgen "Gatis (gatgen)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

A modified EA from the standard delivery: MQL5\Experts\Examples\Moving Average\Moving Average

Parameters "StopLoss" and "TakeProfit" are added. Moreover, if you set parameter "Lots" with a minus, it means that the lot size will never change. For instance, the value of "-0.1" means that the lot of "0.1" will always be the same for all positions.

### Input parameters

* **Lots** - lot size; if parameter "Lots" is set with a minus, the lot size will always be the same;
* **Maximum Risk in percentage** - maximum risk;
* **Decrease factor** - decrease factor;
* **Moving Average period** - period of indicator Moving Average;
* **Moving Average shift** - horizontal shift of indicator Moving Average;
* **StopLoss** - Stop Loss;
* **TakeProfit** - Take Profit.

If you set Stop Loss or Take Profit to zero, it means that the parameter is disabled.
