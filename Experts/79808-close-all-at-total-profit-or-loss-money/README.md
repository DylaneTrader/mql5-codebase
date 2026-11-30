# Close All at Total Profit or Loss (money)

- **Catégorie** : Experts
- **Auteur** : [Gilberto Cardona Velez](https://www.mql5.com/en/users/futurostrader)
- **Publié** : 2026-11-20T10:59Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79808
- **Fichiers** : `Lab_Close_All_Profit_Loss.mq5`

> Utility EA that closes all positions (and optionally deletes pending orders) when the total floating profit reaches your target or the total floating loss reaches your limit, in account currency. It never opens trades.

## Description

Many traders want a simple rule: "close everything when my open trades are up X dollars in total, or down Y dollars". This utility does exactly that and nothing else. It watches the total floating profit of your positions (in account currency) and, when the target or the loss limit is reached, it closes all of them and can also delete pending orders. It never opens trades, so you can run it next to your manual trading or next to any other EA.

![Inputs and logic](https://c.mql5.com/18/562/close_all_profit_loss__1.png "Inputs and logic")

**Inputs**

* **Close when total profit >=** - profit target in account currency (0 = off).
* **Close when total loss >=** - loss limit in account currency, as a positive number (0 = off).
* **Positions to watch** - all symbols, or only the symbol of the chart where the EA is attached.
* **Magic number** - -1 watches every position, 0 only manual trades, any other value only that EA's trades.
* **Include swap** - adds swap to the total.
* **Delete pending orders** - also removes pending orders of the same filter when closing.
* **Stop after one close** - the EA removes itself after closing, so it does not act again by surprise.
* **Max slippage (points)** - deviation allowed for the closing orders.

**How to use:** attach it to any chart and timeframe (the symbol only matters with "Only this chart's symbol"), allow Algo Trading and set your limits. The chart comment shows the number of watched positions and the current total. The check runs on every tick and once per second, and closing is retried up to 3 times if the broker rejects an order.

**Notes:** the amounts are floating profit, not account equity. Commissions charged at opening are not included in the floating profit by MetaTrader. Test it first on a demo account. This is a risk tool, not a strategy: it does not promise profits. Not financial advice.
