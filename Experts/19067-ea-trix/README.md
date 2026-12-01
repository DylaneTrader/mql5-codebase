# EA Trix

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-11-03T12:31Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19067
- **Fichiers** : `EA_Trix.mq5`, `TRIX_ARROWS.mq5`

> An expert advisor based on the TRIX ARROWS indicator.

## Description

**Author of the idea**: [bobby](/en/users/funyoo "bobby (funyoo)"), **mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor trades following the [TRIX ARROWS](/en/code/19056 "TRIX ARROWS - indicator for MetaTrader 5") indicator signals:

The [Triple Exponential Average (TRIX)](/en/code/76 "Triple Exponential Average (TRIX) - indicator for MetaTrader 5") indicator with an additional signal line and arrows displayed at the intersection of the main and the signal lines.

The principle for determining the intersection of the main and the signal lines:

* If on the previous bar the signal line was below the main one, and on the current bar the signal line is above the main one, it is an "UP" signal.
* If on the previous bar the signal line was above the main one, and on the current bar the signal line is below the main one, it is a "DOWN" signal.

![TRIX ARROWS](https://c.mql5.com/18/281/TRIX_ARROWS__3.png "TRIX ARROWS")

Testing results on EURUSD, H1:

![EA Trix](https://c.mql5.com/18/281/EA_Trix__1.png "EA Trix")
