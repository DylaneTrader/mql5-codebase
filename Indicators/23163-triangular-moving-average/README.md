# Triangular moving average

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-09T21:16Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23163
- **Fichiers** : `Triangular_moving_average.mq5`

> Triangular moving average

## Description

**Theory:**

Triangular moving average is a sort of a weighted moving average that is known for very smooth results. The weights in the triangular moving average are adding more weight  to central values of the averaged data. Hence the coefficients are specifically distributed. Some of the examples that can give a clear picture of the coefficients progression:

> > ```
> > period 1 : 1
> > period 2 : 1 1
> > period 3 : 1 2 1
> > period 4 : 1 2 2 1
> > period 5 : 1 2 3 2 1
> > period 6 : 1 2 3 3 2 1
> > period 7 : 1 2 3 4 3 2 1
> > period 8 : 1 2 3 4 4 3 2 1
> > period 9 : 1 2 3 4 5 4 3 2 1
> > ```
> >
> > and so on and on ...

There are several implementations and definitions of the triangular moving average. Some are accurate and some are not (the "not accurate" never realized that you can not have same average value for odd and even period). Some are actually a funny interpretation of what has been talked about triangular moving average over and over. The accurate methods mainly lack only one thing : they are looped over and over and for longer periods the execution speed becomes critical.

**This version:**

Solves the execution speed while producing accurate results (there are no same average values for odd and even periods :))

**Usage:**

You can use the color change as signal. Be advised that, unlike the many that are mixing centered TMA with the TMA, this is not the centered TMA and it does not recalculate / repaint.

![](https://c.mql5.com/18/290/cb__13.png)
