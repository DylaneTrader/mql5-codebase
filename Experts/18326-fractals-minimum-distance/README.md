# Fractals minimum distance

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-08-10T10:27Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18326
- **Fichiers** : `Fractals_minimum_distance.mq5`

> The EA trades based on the Fractals indicator. Lot calculation: percentage of free margin.

## Description

The EA trades based on the Fractals indicator. It only trades at the emergence of a new bar. Lot calculation: percentage of free margin. When an upward fractal is found, a Sell signal is generated and all Buy positions are closed. When a downward fractal is found, a Buy signal is generated and all Sell positions are closed.

For optimization purposes.

Two input parameters simplify configuration:

* ***Distance (in pips)***
* and ***Signal bar***

![Fractal minimum distance](https://c.mql5.com/18/281/USDJPYM15__1.png "Fractal minimum distance")

Fractals minimum distance. The "Distance" parameter

***Signal bar*** — bar number (relative to the current one) on which the fractal is checked.
