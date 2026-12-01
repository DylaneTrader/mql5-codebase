# ExFractals

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-07-09T13:38Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21086
- **Fichiers** : `ExFractals.mq5`, `exvol.mq5`

> An Expert Advisor based on iFractals (Fractals) and on custom indicator ExVol.

## Description

**Idea by**: [Alex](/en/users/executer1 "Alex (Executer1)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA uses custom indicator [ExVol](/en/code/6984 "ExVol - an indicator for MetaTrader 5"):

![ExVol](https://c.mql5.com/18/285/ExVol__1.png "ExVol")

Separate stop loss, take profit, and trailing are used for BUY and SELL positions.

### Inputs

* **Maximum Risk in percentage** - lot size calculations, the maximum risk parameter;
* **Descrease factor** - lot size calculations; decrease it, if there are many losing trades;
* **Stop Loss Buy** - stop loss for BUY positions;
* **Stop Loss Sell** - stop loss for SELL positions;
* **Take Profit Buy** - take profit for BUY positions;
* **Take Profit Sell** - take profit for SELL positions;
* **Trailing Stop Buy** - trailing for BUY positions;
* **Trailing Stop Sell** - trailing for SELL positions;
* **Trailing Step** - trailing step (common for both BUY and SELL positions);
* **ExVol: ExPeriod** - parameter of custom indicator "ExVol";
* **magic number** - unique identifier for the EA.

Example of testing on EURUSD,M15:

![ExFractals](https://c.mql5.com/18/285/ExFractals__1.png "ExFractals")
