# Improve

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-04-18T17:24Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20222
- **Fichiers** : `Improve.mq5`

> An Expert Advisor based on two iMAs (Moving Average,MA) and one iRSI (Relative Strength Index, RSI). It tracks virtual profit. Works on two symbols.

## Description

**The author of the idea**: [Mark](/en/users/cybernet69 "Mark (cybernet69)"), **the MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor searches for position opening conditions only on a new bar (performs operations at the moment of new bar emergence), while **Virtual Profit** is controlled on every tick. When a condition for opening a position is found (a check is performed for the Base symbol on which the EA is running), the EA opens two positions at once: on the Base symbol and on the **Hedge symbol**.

An example of launch on the USDJPY symbol, while the **Hedge symbol** is USDCHF:

![Improve](https://c.mql5.com/18/283/Improve__1.png "Improve")

### Input Parameters

* **Lots** - position volume for each symbol;
* **Virtual Profit (in money)** - profit (in money), after reaching which all positions will be closed;
* **Hedge symbol** - the second symbol;

* Fast Moving Average Parameters:
  + MA Fast: averaging period;
  + MA Fast: horizontal shift;
  + MA Fast: smoothing type;
  + MA Fast: type of price;
  + MA Slow: averaging period.

* Slow Moving Average Parameters:
  + MA Slow: horizontal shift;
  + MA Slow: smoothing type;
  + MA Slow: type of price.

* RSI Parameters:
  + RSI: averaging period;
  + RSI: type of price.

* **magic number** - unique identifier for the EA.
