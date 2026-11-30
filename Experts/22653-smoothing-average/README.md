# Smoothing Average

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-28T13:12Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22653
- **Fichiers** : `Smoothing_Average.mq5`

> An EA based on indicator iMA (Moving Average, MA). Reverse of signals. Lot size is either fixed or based on risk percentage.

## Description

**Idea by:** [Rietsuiker](/en/users/rietsuiker "Rietsuiker")

**Code mq5 by:** [barabashkakvn](/en/users/barabashkakvn)

The EA trades on iMA (Moving Average, MA). It holds no more than one position in the market.

**Opening rules (Revers signals == false):**

* Open BUY: Price ASK > MA on bar #0 - **MA delta**
* Open SELL: Price BID < MA on bar #0 + **MA delta**

If **Revers signals** == true, then the open signals will be reversed.

**Closing rules (Revers signals == false):**

* Close BUY: Price ASK **<** MA on bar #0 - (**MA delta \* MA delta coefficient for close**)
* Close SELL: Price BID > MA on bar #0 + (**MA delta \* MA delta coefficient for close**)

If **Revers signals** == true, then the close signals will be reversed.

**MA delta** is the distance between the indicator and the price.
