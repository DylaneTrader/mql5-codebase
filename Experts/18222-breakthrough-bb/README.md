# Breakthrough_BB

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-04-27T17:27Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18222
- **Fichiers** : `Breakthrough_BB.mq5`

> Advisor on the signals of the indicators Bollinger Bands and Moving Average.

## Description

**The author of the idea** — [Viktor Fateev](/ru/users/fateevvv "Viktor Fateev (FateevVV)"), **mq5 author**— [barabashkakvn](/ru/users/barabashkakvn).

**Author**:

The system is not mine, it was described by Chuck LeBo and David Lucas.

This EA uses the following purchase rules:

1. MA\_Long should go up - this is a filter.

2 The closing price must cross from the bottom to the top of the upper Bollinger Boundary (BB\_Up).

3 When buying, set the stop at the lower Bollinger Border minus the reserve points.

Exit:

When crossing the price of closing the middle Bollinger line from top to bottom.

The GBPUSD, H1 pair is recommended.
