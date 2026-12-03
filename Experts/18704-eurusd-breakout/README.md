# EURUSD breakout

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-08-10T12:55Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18704
- **Fichiers** : `EURUSD_breakout.mq5`

> The EA trades during two trading sessions, starting at the specified session beginning time. Stop Loss. Take Profit.

## Description

**Author of the idea** — [John Smith](/en/users/scriptor "Scriptor"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The EA trades during two trading sessions, starting at the specified session beginning time. Stop Loss. Take Profit.

**Inputs:**

* ***Start\_hour\_EU\_session*** — the beginning of the European session (hours)
* ***Start\_hour\_US\_session*** — the beginning of the American session (hours)
* ***End\_hour\_US\_session*** — the end of the American session (hours)
* ***Small EU Session (in pips)*** — the minimum session length
* ***Trade on Monday*** —  enable/disable trading on Monday
* ***Lots*** — position lot volume
* ***Stop Loss***
* ***Take Profit***

Testing results on EURUSD, M15:

![EURUSD breakout](https://c.mql5.com/18/281/EURUSD_breakout__1.png "EURUSD breakout")
