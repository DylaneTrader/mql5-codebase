# Daily Loss and Profit Lock

- **Catégorie** : Experts
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-11-20T10:21Z
- **Mis à jour** : 2026-11-30T00:41Z
- **Source** : https://www.mql5.com/en/code/79825
- **Fichiers** : `Daily_Loss_and_Profit_Lock.mq5`

> Daily loss limit EA for MT5 on prop firm and funded accounts, Gold (XAUUSD), forex and indices: closes every position at the daily loss or profit limit, deletes pending orders and locks trading until the next day. Open source code.

## Description

Funded accounts on Gold (XAUUSD) and forex are lost on one bad day more often than on a bad month. This utility EA watches the account equity every second, compares it with the equity at the start of the trading day and, when the day loss reaches your limit, 4 percent by default, it closes every position and deletes the pending orders.

After that the day stays locked. Any new position that appears, from you or from another EA, is closed right away until the next day start, 00:00 server time by default. You can also lock the day on a profit target, and set an overall loss from the starting balance that keeps the account locked until you remove the EA.

It never opens trades. A market close can fill worse than the limit on a fast move or a gap, so set it a little inside the real rule of your prop firm.

![Daily Loss and Profit Lock closing the positions at the daily loss limit and locking the day on a XAUUSD M15 chart in MetaTrader 5](https://c.mql5.com/18/562/xpro_daily_loss_and_profit_lock.png)

### Settings

* **How the limits are measured**: percent of the equity at the day start (default) or money in the account currency.
* **Daily loss limit**: 4 by default, 0 turns it off. **Daily profit target** that also locks the day: off by default.
* **Overall loss** from the starting balance (off by default) and the **starting balance** it uses (0 = balance when the EA is attached).
* **Positions the guard controls**: every position on the account (default) or only one magic number.
* **Delete pending orders** when a limit is hit and **close any new position** until the next day: both on.
* **Day start**: 00:00 server time, HH:MM. Set it to the reset time of your prop firm.
* **Warning** when 75 percent of the daily limit is used, once per day. 0 turns it off.
* **Slippage** when closing, **popup** and **push** alerts, and the **status** text on the chart.

### What it needs

Attach it to one chart, any symbol and any timeframe. It works on every symbol of the account, not only the chart symbol, and runs on a 1 second timer so it reacts even when the chart symbol is quiet. AutoTrading must be on so it can close positions. The day start equity is taken when the day begins or when you attach it, whichever comes later, so attach it before you start trading. If the terminal is closed, nothing is watched. Push notifications need your MetaQuotes ID in the terminal options.

### Make it yours

Test it in the strategy tester next to your own EA on XAUUSD, EURUSD, GBPUSD, US30 or NAS100, with the money mode, to see where the lock would have stopped a bad day. XP\_Guard holds every check, so a weekly limit, a maximum number of trades per day or a news pause go there. XP\_CloseAll and XP\_DeletePending are ready to copy into any EA that needs an emergency exit.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. Questions, suggestions and your own tests are welcome in the comments below.

Related: [Trailing Stop Breakeven Manager](https://www.mql5.com/en/code/79064 "https://www.mql5.com/en/code/79064"), [Partial Close Multi TP Manager](https://www.mql5.com/en/code/78821 "https://www.mql5.com/en/code/78821"), [Risk Lot Size Calculator Panel](https://www.mql5.com/en/code/79402 "https://www.mql5.com/en/code/79402"), [Basket Pair Closer](https://www.mql5.com/en/code/78799 "https://www.mql5.com/en/code/78799").

### Changelog

v1.0 (2026-11-20): initial release.
