# Price Impulse

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T09:56Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20501
- **Fichiers** : `Price_Impulse.mq5`

> The EA waits for the price to pass XXX points within NNN ticks.

## Description

**Idea by**: [Nikolay](/en/users/runik "Nikolay (runik)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA uses reference to REAL TICKS using the [CopyTicks](/en/docs/series/copyticks "MQL5 Reference → Access to Timeseries and Indicators → CopyTicks") function - it waits for the price to pass NNN points within XXX ticks.

### Inputs

* Lots - the size of the position to be opened (in lots)
* Stop Loss - Stop Loss
* Take Profit - Take Profit
* the price must pass NNN points
* within XXX ticks
* the minimum delay between trades (in seconds)

![Price Impuls](https://c.mql5.com/18/284/Price_Impuls__1.png "Price Impulse")
