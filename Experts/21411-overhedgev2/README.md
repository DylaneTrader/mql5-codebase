# OverHedgeV2

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-08-23T12:40Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21411
- **Fichiers** : `OverHedgeV2.mq5`

> Hedging positions. Working on a new bar.

## Description

**The author of the idea** - [Scriptor](/en/users/scriptor "Scriptor (Scriptor)").

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn).

Closing positions

This EA sets the level of the total profit of all positions (opened by the EA) in points - "**Total Profit Target**" parameter. At the same time, there is a limitation: not a single PROFITABLE position may have profit LESS than "**Minimal Profit Target**". Thus, the minimum profit threshold in points for positions is set. This approach gives a more qualitative profitability graph than the standard approach of closing the position by profit expressed in money.

Defining a trend

* Moving Average "Short" is ABOVE Moving Average "Long" on "**Minimum distance between MA's to determine the trend**" - upward trend
* Moving Average "Short" is BELOW Moving Average "Long" on "**Minimum distance between MA's to determine the trend**" - downward trend

Inputs

* Start Lots - initial lot
* Base (Lot=Start Lots \* MathPow(Base,Number of open positions)) - basis for exponentiation, used to calculate position volume
* Shutdown Grid - forced closing of all positions and EA operation stop
* Tunnel width (in pips)
* Total Profit Target (in pips)
* Minimal Profit Target (in pips)
* MA Short: averaging period
* MA Long: averaging period
* Minimum distance between MA's to determine the trend (in pips) - minimum distance between indicators for defining a trend
* magic number - unique EA identifier

Test for EURUSD M5:

![OverHedgeV2 EURUSD M5 1](https://c.mql5.com/18/286/OverHedgeV2_EURUSD_M5_1__1.png "OverHedgeV2 EURUSD M5 1")

![OverHedgeV2 EURUSD M5 2](https://c.mql5.com/18/286/OverHedgeV2_EURUSD_M5_2__1.png "OverHedgeV2 EURUSD M5 2")

![OverHedgeV2 EURUSD M5 3](https://c.mql5.com/18/286/OverHedgeV2_EURUSD_M5_3__1.png "OverHedgeV2 EURUSD M5 3")
