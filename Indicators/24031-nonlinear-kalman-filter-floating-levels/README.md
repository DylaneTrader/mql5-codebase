# Nonlinear Kalman filter - floating levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-07T12:01Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24031
- **Fichiers** : `Nonlinear_Kalman_filter_uflf.mq5`

> Nonlinear Kalman filter - floating levels

## Description

**Theory :**

John Ehlers describes what he calls the nonlinear Kalman filter in the following way :

> > > * Take EMA of price (better, a 3 Pole filter).
> > > * Take the difference (delta) between Price and its EMA.
> > > * Take an EMA of delta (or a 3 Pole filter):
> > >   + Smoothing will help reduce whipsaws.
> > >   + Ideally, smoothing introduces no major trend mode lag because delta is detrended.
> > > * Add the smoothed delta to EMA for a zero lag curve.
> > > * Add 2\*(smoothed delta) to EMA for a smoother predictive line.

In order to add signals other than simple slope direction change, in this version you can chose 3 types of color changes :

* color change on slope
* color change on outer (floating) levels cross
* color change on middle (floating) level (sort of a "zero line") cross

**Usage :**

You can use the color changes as signals

![](https://c.mql5.com/18/291/cb__109.png)
