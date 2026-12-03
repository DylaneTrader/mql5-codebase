# TrailingStop

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-03-02T09:54Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17263
- **Fichiers** : `TrailingStop.mq5`

> An example of an Expert Advisor with a Trailing Stop implementation.

## Description

This is a simple Expert Advisor with an implemented trailing stop.

It has only two parameters:

![TrailingStop Inputs](https://c.mql5.com/18/280/TrailingStop_Inputs__1.png "TrailingStop Inputs")

TrailingStop — the distance between the price and the Stop Loss level.

TrailingStep — protection against to frequent modification of position.

How TrailingStop works — the example of the Buy position:

Originally the StopLoss of a position is equal to zero, we wait for the following condition to be met

if(m\_symbol.Bid()-ExtTrailingStop>m\_position.PriceOpen())

— i.e. when the Bid minus TrailingStop is greater than the position open price PriceOpen:

![TrailingStop sl to priceopen](https://c.mql5.com/18/280/TrailingStop_sl_to_priceopen__1.png "TrailingStop sl to priceopen")

StopLoss is moved to the PriceOpen level (position open price):

![TrailingStop sl to priceopen result.png](https://c.mql5.com/18/280/TrailingStop_sl_to_priceopen_result__1.png "TrailingStop sl to priceopen result.png")

now, when the position has StopLoss (i.e. when StopLoss is not equal to zero), wait for the following condition to be met:

if(m\_symbol.Bid()-ExtTrailingStop-ExtTrailingStep>m\_position.StopLoss())

— i.e. when the Bid minus TrailingStop minus TrailingStep is greater than the StopLoss price: So here we need to additionally check TrailingStep — this prevent position modification on every tick:

![TrailingStop trailing](https://c.mql5.com/18/280/TrailingStop_trailing__1.png "TrailingStop trailing")

StopLoss is then moved to Bid minus TrailingStop:

![TrailingStop trailing result.png](https://c.mql5.com/18/280/TrailingStop_trailing_result__1.png "TrailingStop trailing result.png")

Here is why we need a protection in the form of TrailingStep:

![TrailingStop non trailing](https://c.mql5.com/18/280/TrailingStop_non_trailing__1.png "TrailingStop non trailing")
