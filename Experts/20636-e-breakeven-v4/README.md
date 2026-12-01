# e_Breakeven_v4

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:29Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20636
- **Fichiers** : `e_Breakeven_v4.mq5`

> An assistant Expert Advisor. It moves positions to a breakeven and then enables trailing.

## Description

**Idea by**: [Dmitry Tolmachev](/ru/users/todem "Dmitry Tolmachev (todem)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

Assistant EA: It moves the positions to a breakeven, after which trailing is enabled.

### It only has three parameters

* **Trailing Stop (in pips)** - trailing;
* **Trailing Step (in pips)** - trailing step, which is also the level, to which the Stop Loss is moved to a breakeven;
* **magic number** - unique identifier for the EA.

Examples below shows how to work with default parameters:

![e_Breakeven_v4](https://c.mql5.com/18/284/e_Breakeven_v4__2.gif "e_Breakeven_v4")
