# Ichimoku

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-04-18T17:07Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20148
- **Fichiers** : `Ichimoku.mq5`

> An Expert Advisor based on the iIchimoku (Ichimoku Kinko Hyo) indicator. Separate Stop Loss, Take Profit and Trailing Stop for BUY and SELL positions. The EA operation time is configurable. A check is performed on the current bar: only one position can be opened.

## Description

**The author of the idea**: [artem1985](/en/users/artem1985 "artem1985 (artem1985)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

BUY position opening rule:

Tenkan-sen on bar #1 < Kijun-sen on bar #0 **AND**  
Tenkan-sen on bar #0 >= Kijun-sen on bar #0 **AND**  
 Close of bar #0 > Senkou Span B on bar #0

![Ichimoku BUY opening rule](https://c.mql5.com/18/283/Ichimoku_BUY_opening_rule__1.png "Ichimoku BUY opening rule")

The following rule is applied for opening SELL positions (the difference from the BUY rule is marked with color):

Tenkan-sen on bar #1 > Kijun-sen on bar #0 **AND**  
 Tenkan-sen on bar #0 <= Kijun-sen on bar #0 **AND**  
 Close of bar #0 < Senkou Span B on bar #0.

Test on EURUSD,D1:

![Ichimoku D1](https://c.mql5.com/18/283/Ichimoku_D1__1.png "Ichimoku D1")

### Input Parameters

* **Lots** - position volume;
* **Stop Loss BUY** (in pips) - stop loss of a BUY position;
* **Take Profit BUY** (in pips) - take profit of a BUY position;
* **Stop Loss SELL** (in pips) - stop loss of a SELL position;
* **Take Profit SELL** (in pips) - take profit of a SELL position;
* **Trailing Stop BUY** (in pips) - trailing stop of a BUY position;
* **Trailing Stop SEL**L (in pips) - trailing stop of a SELL position;
* **Use trade hours** - enable/disable the time filter;
* **Start hour** - operation start hour;
* **End hour** - operation end hour;
* **Ichimoku: period of Tenkan-sen**;
* **Ichimoku: period of Kijun-sen**;
* **Ichimoku: period of Senkou Span B**;
* **magic number** - Expert Advisor's unique identifier.
