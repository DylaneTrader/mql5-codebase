# BARS Alligator

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T18:06Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22384
- **Fichiers** : `BARS_Alligator.mq5`

> The Expert Advisor based on iAlligator (Alligator) indicator.

## Description

**The author of the idea** - [Michael](/en/users/bars "Michael (BARS)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA only operates when a new bar appears. If we set **Maximum positions** to "1", the EA works on netting accounts as well. Trading signals are taken from bars #1 and #2 of the iAlligator (Alligator) indicator.

![](https://c.mql5.com/18/288/2018-09-18_18h30_31__1.png)

It is possible to specify stop loss (**Stop Loss**), take profit (**Take Profit**) and trailing.

A position size can be set as a fixed volume (set **Money management** to **Constant lot**) or a dynamic one - in risk % (set **Money management** to **Risk in percent for a deal**). **The value for "Money management"** defines a lot size or a risk %, accordingly.
