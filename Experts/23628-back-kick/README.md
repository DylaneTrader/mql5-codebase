# Back kick

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2025-04-04T10:53Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23628
- **Fichiers** : `Back_kick.mq5`

> Algorithm cycle: when there are no open positions, open two opposite positions. Wait for both positions to close.

## Description

**Author of the idea** - alex

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

**ATTENTION: Expert Advisor ONLY for hedge accounts!**

The Expert Advisor opens two multidirectional positions. As soon as both positions are closed (by triggering Stop Loss or Take Profit), two multidirectional positions will be opened again on a new bar.

From the parameters only Stop Loss and Take Profit are available. No trailing and no indicators are used.

USDJPY, H1:

![Back kick](https://c.mql5.com/18/160/2018-12-12_10h50_36.png "Back kick")
