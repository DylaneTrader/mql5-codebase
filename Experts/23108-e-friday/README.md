# E-Friday

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-11-20T12:45Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23108
- **Fichiers** : `E-Friday.mq5`

> Have a look at the daily bar #1. Position trailing.

## Description

**The author of the idea** - [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA opens only one position at a time, therefore it is able to work both on hedging and netting accounts. It works on every tick. Trading is completely disabled on Friday.

BUY signal:

Open D1 #1 > Close D1 #1

SELL signal:

Open D1 #1 < Close D1 #1

A position can be opened only if the current hour of the trade server is equal to "**Hour of opening a position**". This condition imposes a restriction on a timeframe: it should not exceed H1.

If "**Use "Position Closing Hour**" is "true", position is closed at "**Position Closing Hour**".
