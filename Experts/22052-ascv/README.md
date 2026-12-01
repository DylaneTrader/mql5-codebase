# ASCV

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T15:39Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22052
- **Fichiers** : `ASCV.mq5`

> The Expert Advisor based on BrainTrend1Sig indicator

## Description

**The author of the idea** - [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA applies [BrainTrend1Sig](/en/code/392) indicator:

![BrainTrend1Sig](https://c.mql5.com/18/287/BrainTrend1Sig__1.png "BrainTrend1Sig")

The following parameters are responsible for its settings

* BrainTrend1: ATR averaging period
* BrainTrend1: STO averaging period
* BrainTrend1: STO smoothing typeBrainTrend1: STO type of price

The EA trails positions per each tick (only if trailing is enabled, i.e. if **Trailing Stop** is above zero). Checking a trading signal by the indicator is performed only when a new bar appears. The signal from the indicator is removed on bar #1. **Reverse** allows you to reverse trading signals.

EURUSD,H1:

![ASCV](https://c.mql5.com/18/287/ASCV__1.png "ASCV")
