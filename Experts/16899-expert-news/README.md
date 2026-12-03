# Expert NEWS

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T17:11Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16899
- **Fichiers** : `Expert_NEWS.mq5`

> Expert NEWS - MetaTrader 5 Expert Advisor. BuyStop and SellStop pending orders.

## Description

**Author of the idea** — [Vladimir Khlystov](/en/users/cmillion "Vladimir Khlystov (cmillion)"), **author of the mq5 code** — [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor trades on the market jumps using no indicators.

The idea behind the EA is that stop orders move on the set distance from the current price discretely in time.

If the price moves sharply to one side, the Expert Advisor simply has no time to move the order and therefore, it becomes a market one.

The order trailing is activated afterwards.
