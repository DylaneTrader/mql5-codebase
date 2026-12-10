# Fractal_Channel

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:05Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22723
- **Fichiers** : `Fractal_Channel.mq5`

> Indicator Fractal Channel

## Description

Channel-based indicator Fractal Channel draws a channel based on fractals with a given dimension.

It has one adjustable parameter:

* **Farme** - frame size for searching for the fractal

*Frame shall be a window consisting the number of bars, in which one fractal must fit.*

*For a 1x1 fractal (left bar + central bar + right bar), the frame size must be 3,  
For a 2x2 fractal, the frame size = 5 (two left bars + one central bar + two right bars), etc.*

![](https://c.mql5.com/18/289/Fractal_Channel__1.png)

Fig.1. Frame = 3 (standard fractal size)

![](https://c.mql5.com/18/289/Fractal_Channel_fr__1.png)

Fig. 1. Fractal Channel + Fractals, Frame = 3
