# Simple EA

- **Catégorie** : Experts
- **Auteur** : [Viktor Mossekhin](https://www.mql5.com/en/users/vicmos)
- **Publié** : 2014-04-15T14:12Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2200
- **Fichiers** : `simple.mq5`

> The simplest robot that buys and sells!

## Description

The simplest robot that buys and sells!

It is based on the EA description on the [forum](/ru/forum/18254):

"The idea is to buy (say) some 0.01 lot at the current price. Once the price increases by (say) 46 points, the deal is closed (with a profit). Then repeat, etc. But if the price goes in the wrong direction (say) 31 points, the deal is closed (but with a loss). And a sell deal is then opened. After the price makes 46 points down, close with a profit or if goes 31 up, close with a negative result. And so on, the cycle is repeated "
