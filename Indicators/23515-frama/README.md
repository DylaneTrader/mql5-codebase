# Frama

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-05T16:19Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23515
- **Fichiers** : `Frama.mq5`

> Fractal Adaptive Moving Average -

## Description

**Theory :**

> > As described by John Ehlers :  
> >   
> > We could measure the fractal dimension of prices by covering the curve with a series of small boxes.  This is burdensome task, but if we note that the price samples are uniformly spaced, we note that the box count is approximately the average slope of the curve. Therefore, we can estimate the box count as the highest price during an interval minus the lowest price during that interval , divided by the length of the interval itself.  The equation for the number of boxes is then:  
> >   
> >       N1 = (HighestPrice – LowestPrice) / Length  
> >   
> >  We compute the fractal dimension by computing “N” over two equal intervals to get the averaging over each interval.  Box1 covers the period from 0 to T  bars ago.  Box2 covers the period from T to 2T bars ago.  Therefore, N1=(HighestPrice – LowestPrice) over the interval from 0 to T, divided by T. Similarly, N2=(HighestPrice – LowestPrice) over the interval from T to 2T, divided by T.  We also define a N3 = (HighestPrice – LowestPrice) over the entire interval from 0 to 2 T , divided by 2T.  Since we are looking backwards in time, the slope computation of the fractal dimension is D = (Log(N1+N2) + Log(n3)) / Log(2)

There are a few versions of frama already available for mt4 as well as for mt5. Some are Calculating correctly, but when it comes to mt5, they are probably too slow. Some are calculating incorrectly (giving a false impression that used period is really the calculating period). This version is doing both : it is calculating correctly and is doing it in a fast enough mode

As an addition, there is an option that does not exist in the original frama : the choice how to calculate the the highest high and lowest low. As usual;, some of Ehlers' explanations are vague. As it is obvious for the above description, the highest high and lowest low can be either "highest price" and "lowest price" - as it is described in the original definition - or it can be "highest high" and "lowest low", which is how, for some strange reason, Ehlers' decided to do the original code, even though he did not describe it that way. This version adds an option to do it either way.

When using the actual chosen price for highest high and lowest low for fractal estyimation, the indicator is much more responsive, and is much closer to what we should expect from used periods of calculations

**Usage :**

It can be used the usual way (the way any average type indicator is used)

![](https://c.mql5.com/18/291/cb__7.png)
