# Barebone Gradient Candles

- **Catégorie** : Indicators
- **Auteur** : [Mateus Matucuma Teixeira](https://www.mql5.com/en/users/brmateus2)
- **Publié** : 2021-06-24T22:39Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/35362
- **Fichiers** : `Barebone_Gradient_Candles.mq5`

> Colored Candlestick exemplifying a gradient. It was somewhat hard to find a good working example of DRAW_COLOR_CANDLES that was understandable, most of the comments were useless, and the documentation lacks to even specify the plot limitations (PLOT_COLOR_INDEXES being limited to 64 in length, [0; 63]) or which order the functions should be called.

## Description

Colored Candlestick exemplifying a gradient. It was somewhat hard to find a good working example of DRAW\_COLOR\_CANDLES that was understandable, most of the comments were useless, and the documentation lacks to even specify the plot limitations (PLOT\_COLOR\_INDEXES being limited to 64 in length, [0; 63]) or which order the functions should be called.

I also had a hard time finding a working algorithm for moving a X color towards a Y color (I believe this is called Gradient?); this code contains a math function which returns a gradient from X towards Y and I would love to know if someone has a better way of doing that.

Feel free to suggest patches in the comments, this code is a work-in-progress and free for all - you can also remove the licensing properties if you wish, but should maintain a // AUTHORS: list commented.

Changelog

v1.01 - Fix the order, was inverted (was missing a 1.0 - percentage calc)

[![Working example](https://c.mql5.com/18/294/Barebone_Gradient_Candles__3.png "Working example")](https://c.mql5.com/18/294/Barebone_Gradient_Candles__2.png "https://c.mql5.com/18/98/Barebone_Gradient_Candles.PNG")
