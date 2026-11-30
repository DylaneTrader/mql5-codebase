# Two PerBar

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-18T19:19Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22465
- **Fichiers** : `Two_PerBar_.mq5`

> Simultaneous opening of two oppositely directed positions

## Description

**The author of the idea** - [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor is designed to work only on hedge accounts: it opens BUY and SELL positions at once.

Inputs:

* Lots - position volume if there are no open positions at the moment
* Lots coefficient - position increase ratio if there are open positions at the moment
* Lots max - maximum volume limitation
* Take Profit (in points) - take profit set in points
* magic number - unique EA identifier

Example of "points":

![19 points](https://c.mql5.com/18/288/19_points__1.png "19 points")

When a new bar appears, the EA closes positions and opens BUY and SELL ones simultaneously. The expectation is that within the bar, one of the positions will close by take profit and the trend will reverse a little.
