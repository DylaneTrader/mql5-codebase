# Russian20-hp1

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-09-27T16:11Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21852
- **Fichiers** : `Russian20-hp1.mq5`

> An Expert Advisor based on iMA (Moving Average, MA) and iMomentum (Momentum).

## Description

**Idea by**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor is based on the trend indicator iMA (Moving Average, MA) and the iMomentum oscillator (Momentum). It can work on every tick (**Work on every tick** = "***true***") and only at the new bar emergence time (**work on every tick** = "***false***").

The **work timeframe** parameter means the timeframe, on which indicators are created and the bar close prices of which are used.

For Buy and Sell positions, you can separately set Stop Loss (**Stop Loss Buy**, **Stop Loss Sell**) and Take Profit (**Take Profit Buy,** **Take Profit Sell**). If you want to disable any of these options, set the appropriate parameter to "0.0".

**Trading Signals**

If there are no open positions, then position opening signals can be checked:

* BUY opening signal: (Close of bar #0 > Moving Average on bar #0) AND (Momentum on bar #0 >100.0) AND (Close of bar #0 > Close of bar #1)
* SELL opening signal: (Close of bar #0 < Moving Average on bar #0) AND (Momentum on bar #0 <100.0) AND (Close of bar #0 < Close of bar #1)

When there are open positions, the possibility of closing is checked:

* A signal to close BUY: (Momentum on bar #0 <100.0)
* A Signal to close SELL: (Momentum on bar #0 >100.0))

The results of optimization of **work on every tick** and **work timeframe** for EURUSD are provided as default EA parameters. Results of EURUSD testing with default parameters:

![Russian20-hp1](https://c.mql5.com/18/287/Russian20-hp1__1.png "Russian20-hp1")
