# Pinball machine

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-22T16:24Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17744
- **Fichiers** : `Pinball_machine.mq5`

> Trade direction is chosen based on a random number generator. Stop Loss and Take Profit are set based on the random number generator. Lot calculation based on the risk value as a percentage of free margin. The code contains protection against the "not enough money" error.

## Description

**Author of idea** — [Iurii Tokman](/en/users/satop "Iurii Tokman (satop)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

All parameters of the Expert Advisor are calculated on the basis of a random number generator, including the position direction, Stop Loss and Take Profit. Lot is calculated based on the risk value as a percentage of free margin. Before opening a position, the possibility of opening is checked — protection against the "not enough money" error.

The EA works on any timeframe.
