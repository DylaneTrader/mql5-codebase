# Alexav SpeedUp M1

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-04-18T17:13Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20166
- **Fichiers** : `Alexav_SpeedUp_M1.mq5`

> Simultaneous opening of two opposite positions. Trailing Stop.

## Description

**The author of the idea**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)"), **the author of the MQ5 code**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor opens two opposite positions at the moment of formation of a bar.

One of the positions should be closed with Stop Loss, and the other one should close with profit with the help of the Trailing Stop function.

When testing the Expert Advisor, check its parameters in two tick generation modes ("Every tick based on real ticks" and "Every tick"), because positions are only opened on a new bar, while the Trailing function works on every tick (the possibility of trailing is checked on every tick). An example of such a situation when testing on EURUSD, M1:

![](https://c.mql5.com/18/283/2018-03-07_09h06_34__1.png)

![](https://c.mql5.com/18/283/2018-03-07_09h10_33__1.png)
