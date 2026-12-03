# Trade on qualified RSI

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-22T16:35Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17849
- **Fichiers** : `Trade_on_qualified_RSI.mq5`

> A trade strategy based on the RSI indicator. Checks if there is enough money before opening a position.

## Description

**Author of the idea** — [John Smith](https://www.mql5.com/en/users/scriptor "John Smith (Scriptor)"), **author of the MQL5 code** — [barabashkakvn](https://www.mql5.com/en/users/barabashkakvn "https://www.mql5.com/en/users/barabashkakvn").

A trade strategy based on the RSI indicator. Checks if there is enough money before opening a position.

Initial check:

* to open BUY: R‌SI on bar "1" < 45
* to open SELL: R‌SI on bar "1" > 55

Confirmation of opening:

* to open BUY: R‌SI on bars from "2" to "2"+"CountBars" < 45
* to open SELL: R‌SI on bars from "2" to "2"+"CountBars" > 55

Position modification: uses the close price of the bar "1" as the basic value.

The EA shows the following results on H1 with default parameters:

‌![Trade on qualified RSI result](https://c.mql5.com/18/280/Trade_on_qualified_RSI_result__1.png "Trade on qualified RSI result")
