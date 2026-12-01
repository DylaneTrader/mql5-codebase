# Binario

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-18T12:34Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20844
- **Fichiers** : `Binario.mq5`

> Working with pending orders Buy Stop and Sell Stop. A channel of two indicators iMA (Moving Average, MA).

## Description

**Idea by**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

Working with pending orders Buy Stop and Sell Stop. A channel of two indicators iMA (Moving Average, MA).

### Input parameters

* **Take Profit** - Take Profit;
* **Trailing Stop** - trailing;
* **Trailing Step** - trailing step;
* **Lots** - lot size is set manually (a NECESSARY CONDITION: **Risk** must be equal to zero!);
* **Risk** - lot size is calculated automatically, in risk percents per trade (a NECESSARY CONDITION: "Lots" must be equal to zero!);
* **Difference** - offsets from the channel borders;
* **Expert Every Tick** - enable/disable working on every tick;
* **MA PRICE\_HIGH and PRICE\_LOW: averaging period** - indicators averaging period;
* **MA PRICE\_HIGH and PRICE\_LOW: horizontal shift** - indicators horizontal shift;
* **MA PRICE\_HIGH: smoothing type** - averaging type for indicator calculated by High prices;
* **MA PRICE\_LOW: smoothing type** - averaging type for indicator calculated by Low prices;
* **magic number** - unique identifier for the EA.

Trading idea: Forming a channel of two indicators iMA (Moving Average, MA) - one based on prices PRICE\_HIGH and another one on PRICE\_LOW. Pending Buy Stop and Sell Stop orders are placed at the channel boarders. The calculation is on the break-through (catching a strong movement).

![Binario signals](https://c.mql5.com/18/284/Binario_signals__1.png "Binario signals")

The EA can work in modes: On every tick and only when a new bar appears. The mode is defined by parameter **Expert Every Tick**. An example of how parameter **Expert Every Tick** affects the EA operation, exemplified by EURUSD,D1:

![Binario Expert Every Tick false](https://c.mql5.com/18/284/Binario_Expert_Every_Tick_false__1.png "Binario Expert Every Tick false")

![Binario Expert Every Tick true](https://c.mql5.com/18/284/Binario_Expert_Every_Tick_true__1.png "Binario Expert Every Tick true")

Please note that this strategy may have dead seasons, i.e., the times without any entrances, the period of no rollbacks for a currency pair:

![Binario Dead season](https://c.mql5.com/18/284/Binario_Dead_season__1.png "Binario Dead season")
