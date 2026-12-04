# Exp_breakeven_trailing_SL

- **Catégorie** : Experts
- **Auteur** : [Oksana Berenko](https://www.mql5.com/en/users/cat7)
- **Publié** : 2015-12-04T11:43Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14300
- **Fichiers** : `exp_breakeven_trailing_sl.mq5`

> The Expert Advisor transfers to break-even and/or trails positions on every currency pairs or only on the current one.

## Description

The Exp\_breakeven\_trailing\_SL Expert Advisor transfers to break-even and/or trails positions on every currency pairs or only on the current one.

![Parameters](https://c.mql5.com/18/274/varb__1_en__1.png "Parameters")

Adjustable parameters:

1. symbol:

* The EA works only with current currency pair
* or with every positions.

2. magic:

* the EA works with all magic numbers (set -1);
* only with positions opened by user (set magic to 0);
* or with positions opened by other Experts (set the corresponding magic).

3. Next come the break-even and trail sizes. If the parameters are set to 0, then the function will not enabled.

It is possible to choose break-even only, trail only, or both. If trail only is chosen, then the first Stop Loss transfer will be similar to break-even transfer.

* Break-even parameters: plus points — how far the price has to go into the green in order to move Stop Loss by a single step from opening price in step breakeven points
* Trail parameters: plus points — how far the price has to go into the green from opening price for negative Stop Loss, or from Stop Loss price, if it is in the green, in order to move Stop Loss by a single step in trailing step points.

If plus points of the trail are set less than plus points of the break-even, then break-even is triggered first, trail is triggered later.

Comments describe what is enabled — trail and/or break-even or all off, and also the the currency pair the Expert is working with.
