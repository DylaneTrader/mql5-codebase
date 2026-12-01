# x1

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T10:01Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19543
- **Fichiers** : `x1_lot_from_high_to_low.mq5`, `x1_lot_from_low_to_high.mq5`

> Simultaneous opening of opposing positions. Lot management

## Description

**Author of the idea**: [Evgeny](/en/users/z_e_e_d "Evgeny (z_e_e_d)"), **mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

Simultaneous opening of opposing positions. Different lot size management options in two EA versions:

* **x1 lot from low to high.mq5** - a position is initially opened with a minimum lot, further positions are opened with an increased lot.

  Input Parameters:

  + **Max Lots (x Lots maximum)** - ratio for maximum lot calculation ("Max Lots" \* minimum lot);
  + **Stop Loss (in pips)** - Stop Loss value;
  + **Take Profit (in pips)** - Take Profit value;
  + **Minimum profit (in money)** - minimum profit, at which the EA will close all positions and will re-start trading.

* **x1 lot from high to low** - in this version the first position has the maximum lot, the volume of further positions is decreased.

  Input Parameters:

  + **Lots (x Lots minimum)** - ratio for maximum lot calculation ("Max Lots" \* minimum lot);
  + **Stop Loss (in pips)** - Stop Loss value;
  + **Take Profit (in pips)** - Take Profit value;
  + **Minimum profit (in money)** - minimum profit, at which the EA will close all positions and will re-start trading.
