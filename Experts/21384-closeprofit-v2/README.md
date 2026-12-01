# CloseProfit v2

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-08-23T11:20Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21384
- **Fichiers** : `CloseProfit_v2.mq5`

> Closing positions and removing pending orders when reaching a specified profit or loss.

## Description

**Author of the idea:** [Vladimir Khlystov](/en/users/cmillion "Vladimir Khlystov (cmillion)").

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn).

If the profit reaches "***Profit Close***" or the loss reaches "***Loss Close***", all positions are closed, while pending orders are removed.

The "***All Symbols***" parameter is responsible for working on all symbols or only on the current one:

* If "***All Symbols***" is "***true***", the EA works on all symbols
* If "***All Symbols"*** is "***false***", the EA works on the current symbol

The "***magic number***" parameter is a unique ID the EA works with: if it is set to "***0***", the EA works with any magic number.

When launched in the tester (in visual mode), a demo mode is enabled: a BUY position is opened and a Buy Limit pending order is placed:

![](https://c.mql5.com/18/286/CloseProfit_v2__1.gif)
