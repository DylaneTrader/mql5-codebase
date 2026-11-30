# Hedge any positions

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-28T12:57Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22823
- **Fichiers** : `Hedge_any_positions.mq5`

> Opening an opposite position when reaching a profit of N pips

## Description

**Author of the idea** - [Sam](/en/users/powerful20 "Sam (powerful20)")

**Code mq5 by:** [barabashkakvn](/en/users/barabashkakvn)

**The EA works on hedge accounts only!**

The EA tracks all positions regardless of the symbol or magic number.

As soon as a position (opened by another EA or manually) features a loss exceeding or equal to **Losing**, an opposite position is opened. The volume of the opened position is calculated considering **Lot coefficient**.

For each position (opened by another EA or manually), the "Hedge any positions" EA opens an opposite position ONLY ONCE.

**Please note that the EA simply sets the opposite position once without Stop Loss and Take Profit.**
