# Alligator Simple v1.0

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-28T13:00Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22778
- **Fichiers** : `Alligator_Simple_v1_0.mq5`

> The EA uses indicator iAlligator

## Description

**Idea by:** [Nikolay Khrushchev](/en/users/mrgold166 "Nikolay Khrushchev (MrGold166)")

**Code mq5 by:** [barabashkakvn](/en/users/barabashkakvn)

The EA based on iAlligator (Alligator) indicator. It can work both on hedging and netting accounts, since it always holds only one position in the market at a time. If **Every tick** is ***true***, the EA will work at each tick. If ***false*** (default), then the possibility of opening a position will only be checked as soon as a new bar appears.

**Market entry condition**

* BUY:  Lips#1 > Teeth#1 && Teeth#1 > Jaws#1
* SELL:  Lips#1 < Teeth#1 && Teeth#1 < Jaws#1

![](https://c.mql5.com/18/289/2018-10-16_09h53_24__1.png)
