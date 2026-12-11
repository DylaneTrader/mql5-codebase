# Double smoothed stochastic Blau

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-18T15:39Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23278
- **Fichiers** : `DSS_Blau.mq5`

> Double smoothed stochastic Blau

## Description

**Theory:**

This version can easily be tracked down. It was originally published in an TASC article "Double-Smoothed Stochastic" by William Blau and was published way back in 1990. The calculation is defined as:

> > > > ![](https://c.mql5.com/18/290/example__13.png)
> > >
> > > where:  
> > > > C = Current close  
> > > > La = Lowest low in a days  
> > > > Ha = Highest high in a days  
> > > > Ey = y-day exponential moving average  
> > > > Ez = z-day exponential moving average

  

**This version:**

It is calculating as described, and is adding signal/trigger line for easier trend assessment.

**Usage:**

You can use color changes as signals.

![](https://c.mql5.com/18/290/cb__43.png)
