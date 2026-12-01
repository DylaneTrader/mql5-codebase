# SimplePivot

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-08-23T11:15Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21374
- **Fichiers** : `SimplePivot.mq5`

> A simple Pivot. No stop loss and take profit are used.

## Description

**The author of the idea:** Scriptor.

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn).

The EA trades a simple Pivot: each new bar features a trading signal for opening a BUY position. At the same time, the following limitations are built in:

1. The ***Pivot*** itself is calculated as (***High*** of bar#1 + ***Low*** of bar #1) / 2.0;
2. If ***Open*** of bar #0 < ***High*** of bar#1, while ***Open*** of bar #0 > ***Pivot*** is a SELL signal
3. If ***Pivot*** coincides with the previous ***Pivot***, do nothing. If ***Pivots*** are opposite, close the current position and open a new one.

EURUSD,D1:

![SimplePivot](https://c.mql5.com/18/286/SimplePivot__1.png "SimplePivot")
