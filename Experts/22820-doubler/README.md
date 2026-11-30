# Doubler

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-28T12:57Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22820
- **Fichiers** : `Doubler.mq5`

> Simultaneous opening of oppositely directed positions

## Description

**Idea by:** [Boris](/en/users/bobbybo "Boris (bobbybo)")

**Code mq5 by:** [barabashkakvn](/en/users/barabashkakvn)

**The EA works on hedge accounts only!**

A very simple idea: Open two opposite positions simultaneously. However, Stop Loss must be greater than Take Profit. We expect that the Take Profit of one of the positions would trigger first, and then the price would reverse and the Take Profit of the remaining position would trigger.

You can also enable trailing. To do so, pass a value greater than zero to **Trailing Stop**.

For each symbol and timeframe, a separate optimization of parameters is required. For example, the parameters range for optimization on H1 timeframe:

![](https://c.mql5.com/18/289/2018-10-18_07h52_30__1.png)

The Print result parameter displays trading operations logs (opening and modifying the positions).
