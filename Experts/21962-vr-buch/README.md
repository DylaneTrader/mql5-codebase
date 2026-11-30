# VR---BUCH

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T16:00Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21962
- **Fichiers** : `VR---BUCH.mq5`

> The EA is based on the intersection of two iMAs (Moving Average, MA) but with an additional filter: price from ENUM_APPLIED_PRICE

## Description

**Author of the idea**: [Vladimir Pastushak](/en/users/voldemar "Vladimir Pastushak (VOLDEMAR)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA uses an uncommon filter of two iMAs (Moving Average, MA) intersection. The price of bar #0 from the [ENUM\_APPLIED\_PRICE](/en/docs/constants/indicatorconstants/prices#enum_applied_price_enum) enumeration can be set as a filter.

When using the signal filter ("**Fast**" - fast MA, "**Slow**" - slow MA, "**Price**" - price calculated for bar #0 from the [ENUM\_APPLIED\_PRICE](/en/docs/constants/indicatorconstants/prices#enum_applied_price_enum) enumeration)

* Buy: **Fast** > **Slow** AND **Price** > **Fast**
* Sell: **Fast** < **Slow** AND **Price** < **Fast**

Presence of a position on the market is considered:

* if there is no position

+ in case of a Buy signal, open a BUY position
+ in case of a Sell signal, open a SELL position

* if a position is present

+ in case of a Buy signal, close a SELL position
+ in case of a Sell signal, close a BUY position

EURUSD, M5:

![VR---BUCH](https://c.mql5.com/18/287/VR---BUCH__1.png "VR---BUCH")
