# Pipso

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-08-10T10:27Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18333
- **Fichiers** : `Pipso.mq5`

> The EA trades in the specified time interval. It takes into account High and Low within a certain number of bars. The EA includes protection against the "not enough money" error.

## Description

**Author of the idea** — [Evgeny](/en/users/space_cowboy "Evgeny (space_cowboy)").

**MQL5 code author**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA trades in the specified time interval. It takes into account High and Low within a certain number of bars. The EA includes protection against the "not enough money" error.

High and Low are determined at the specified interval of bars. When the low value is broken down, a BUY position is opened. When the high value is broken up, a SELL position is opened.

Before opening BUY, all SELL trades are closed. Before opening SELL, all BUY trades are closed.
