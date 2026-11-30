# hedger

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-02-07T08:58Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23511
- **Fichiers** : `hedger.mq5`

> Protecting a position (hedging)

## Description

**Idea by:** eugene-last

**mq5 code by:** [barabashkakvn](/en/users/barabashkakvn)

The EA hedges a too losing position.

Suppose thereis an open BUY position on a given symbol (the position has been opened by another EA or manually). As soon as the losses on this position, in pips, exceed the pre-defined level of **Drawdown (opening a hedge)**, the EA will open a hedging SELL position with the same lot size. Then that new SELL position will be tracked and, as soon as its losses, in pips, exceed the predefined level of **Drawdown (closing the hedge)**, the EA will close that hedging SELL position.

![hedger](https://c.mql5.com/18/291/2018-12-05_11h07_40__1.png "hedger")

To demonstrate how it works, a BUY position opening operation was added for the TESTER mode only.
