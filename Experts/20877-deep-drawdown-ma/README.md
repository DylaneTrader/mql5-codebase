# Deep Drawdown MA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-18T15:56Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20877
- **Fichiers** : `Deep_Drawdown_MA.mq5`

> The EA opens positions at crossing fast iMA and slow iMA (Moving Average, MA). It has the function of outstaying the losses. It catches the type of the position in OnTradeTransaction.

## Description

**Idea by**: [Vladimir Tkach](/ru/users/net "Vladimir Tkach (net)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA opens trades at the intersection of the fast and the slow MAs. It closes trades if there is a reverse signal.

If the **Close losses** option is enabled, the EA does not close losing positions by the reverse signal, but opens new ones, the Take Profit level for losing positions being moved to their open prices.

The maximum number of positions to be opened during outstaying is limited by parameter **Maximum positions**. The type of the position to be opened is monitored in [OnTradeTransaction](/ru/docs/basis/function/events#ontradetransaction "MQL5 Reference → Language Basics → Functions → Event Handling Functions → OnTradeTransaction").

### Input parameters

* **Lots** - position volume;
* **Maximum positions** - maximum number of positions;
* **Close losses** - whether to close losing positions or not (overstaying);
* **MA Fast: averaging period** - averaging period;
* **MA Fast: horizontal shift** - horizontal shift;
* **MA Fast: type of price** - price type;
* **MA Slow: averaging period** - averaging period;
* **MA Slow: horizontal shift** - averaging period;
* **MA Slow: type of price** - averaging period;
* **MA Fast and Slow: smoothing type** - averaging type (a common parameter for both "Fast" and "Slow");
* **magic number** - unique identifier for the EA.

An example of how overstaying affects trading:

![Deep Drawdown MA losses No](https://c.mql5.com/18/284/Lossless_MA_Close_losses_No__1.png "Deep Drawdown MA losses No")

![Deep Drawdown MA losses Yes](https://c.mql5.com/18/284/Lossless_MA_Close_losses_Yes__1.png "Deep Drawdown MA losses Yes")
