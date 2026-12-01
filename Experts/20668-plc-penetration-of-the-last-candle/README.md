# PLC (penetration of the last candle)

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:39Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20668
- **Fichiers** : `PLC.mq5`

> Placing Buy Stop and Sell Stop on the 5-minute timeframe.

## Description

**Idea by**: [Vyacheslav Barbakov](/en/users/bartolom "Vyacheslav Barbakov (bartolom)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

Trading in the price movement direction with pending Buy Stop and Sell Stop orders on the 5-minute timeframe.

The cycle starts with placing pending orders with 0.01 lots (minimum lots) above the High and below the Low of the preceding candlestick by the value of **Shift OHLC**.

The next Buy Stop / Sell Stop order can be placed above and below the Buy/Sell position (by the value of **Shift of Positions**), respectively.

Upon reaching the **Minimum Profit**, all positions are removed.

When fractals are broken through at the timeframe of 5 minutes and 60 minutes, you can place your orders with doubled and quadruplicated volumes (parameters **Lot increase rate Fractals M5** and **Lot increase rate Fractals H1**).

### Inputs

* **Shift OHLC (in pips)**;
* **Minimum Profit** - profit, at reaching which all positions are closed;
* **Shift of Positions (in pips)** - shifting up from High and down from Low;
* **Lots buy** - Buy volume;
* **Lots sell** - Sell volume;
* **Lot increase rate Fractals M5 ("0" -> off)** - lots increasing factor when the fractal is broken through on M5;
* **Lot increase rate Fractals H1 ("0" -> off)** - lots increasing factor when the fractal is broken through on H1;
* **magic number** - unique identifier for the EA.

Stop Loss / Take Profit levels are not specified.

Testing results on M5 in the "Every tick" mode from 2017.01.16 to 2018.05.01

When using this strategy, you should note that there can be both relatively profitable periods:

![PLC USDCHF](https://c.mql5.com/18/284/PLC_USDCHF__1.png "PLC USDCHF")

and completely losing ones:

![PLC AUDUSD](https://c.mql5.com/18/284/PLC_AUDUSD__1.png "PLC AUDUSD")
