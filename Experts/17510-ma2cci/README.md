# MA2CCI

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T12:14Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17510
- **Fichiers** : `MA2CCI.mq5`

> The trading strategy uses two MA indicators, one ATR and one CCI.

## Description

**Author of the idea** — [George F.Peskov](/en/users/george-on-don "George F.Peskov (George-on-Don)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The trading strategy uses two MA indicators, one ATR and one CCI.

The value of the ATR indicator is used when calculating the Stop Loss level.

The RA uses lot calculation based on the specified percent of margin (for more details see example EA [Money Fixed Margin](/en/code/17282/159029#!tab=code "Money Fixed Margin")).

The checking algorithm before opening a position:

calculation of lot size as a specified percent of margin

↓

calculation of Stop Loss level

↓

checking funds for opening the position

↓

a basic check for Buy and Sell

↓

checking return of the ticket

Results on EURUSD, H1:

![MA2CCI](https://c.mql5.com/18/280/MA2CCI_tester__1.png "MA2CCI")
