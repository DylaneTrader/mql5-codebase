# Basket Guard - closes a basket of positions at loss or profit in percent of balance

- **Catégorie** : Experts
- **Auteur** : [Roman Meskhidze](https://www.mql5.com/en/users/roman_zif)
- **Publié** : 2026-11-20T17:26Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79773
- **Fichiers** : `BasketGuard.mq5`

> Free Expert Advisor that watches a basket of open positions (all, by Magic number or by symbols) and closes the whole basket when floating loss or profit reaches a set percent of balance. Works next to any EA or manual trading.

## Description

Many Expert Advisors (grids, averaging, multi-symbol systems) have no common stop for all their positions. Each order may look fine, but together they can take a large part of the deposit. **Basket Guard** adds such a stop: it watches a basket of positions and closes it when the floating result reaches a percent of balance.

Attach it to any chart of the same account where your EA trades and allow algo trading. One copy watches positions on all symbols. It works on hedging and netting accounts and does not open trades itself.

![Basket Guard panel on the chart](https://c.mql5.com/18/561/basket-guard-panel__1.png "Basket Guard panel on the chart")

Basket Guard panel on the chart

**Features**

* Loss stop for the basket in % of balance
* Optional profit target in % of balance
* Close positions older than N days
* Lock after a loss stop: new positions in the basket are closed until the next day
* Filter by Magic number and by a list of symbols
* Panel on the chart: floating result, risk bar to the loss stop, status

**Inputs**

* Magic number to watch (-1 = all positions)
* Symbols to watch, separated by ';' (empty = all)
* Close basket at loss, % of balance (0 = off), default 10
* Close basket at profit, % of balance (0 = off)
* Close positions older than N days (0 = off)
* After loss stop: close new positions until next day
* Max price deviation, points
* Show information panel, panel accent color, panel corner, panel offset X / Y

**Note.** Positions are closed at market, so in fast markets the result can be worse than the set percent. Closing is done in up to three passes in case of requotes.
