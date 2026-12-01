# Tunnel Method

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T14:50Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22122
- **Fichiers** : `Tunnel_Method.mq5`

> Trading based on three iMAs (Moving Average, MA)

## Description

**The author of the idea** - [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

Trading is based on three iMAs (Moving Average, MA). Two different indicators are compared for BUY and SELL. The necessary condition is a distance between indicators (**Indentation between indicators**) on a compared bar: the compared indicators should be separated from each other at the distance equal to **Indentation between indicators**/2.

You can work on any timeframe. OnTick sends signals for verification with the **Pause** interval.
