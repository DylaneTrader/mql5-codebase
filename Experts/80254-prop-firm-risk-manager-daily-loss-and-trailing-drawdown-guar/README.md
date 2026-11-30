# Prop Firm Risk Manager - daily loss and trailing drawdown guard

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2026-11-29T22:05Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80254
- **Fichiers** : `PropFirm_Risk_Manager.mq5`

> Account guard for prop-firm challenges. It does not open trades: it watches the whole account (manual trades and any EA) and closes everything before the firm's limits are broken. - Daily loss limit: closes all and blocks trading until the next day. - Max drawdown: static or trailing (can lock at the start balance); closes all and locks the account. - Optional profit-target lock, max lots / max positions, Friday close. - On-chart panel (equity, today's P/L, daily and drawdown room left) and push alerts. - Equity peak and lock are saved per account, so a restart does not reset the protection. Main inputs: StartBalance, DailyLossUSD, DDMode, MaxDDUSD, LockAtStart, safety buffers, TargetUSD, MaxOpenLots, MaxOpenPositions, FridayCloseOn, ResetLock. Attach to any one chart, any symbol and timeframe, with Algo Trading enabled.

## Description

![](https://c.mql5.com/18/562/PHOTO-2026-11-29-16-59-11.jpg)

An account guard for prop-firm challenges and funded accounts. It does **not** open trades: it watches the whole account (manual trades and any other EA) and closes everything before the firm's limits are broken.

**How it works**

* **Daily loss limit** - today's loss is measured from the day's starting balance (or equity). When it reaches the limit minus a safety buffer, all positions are closed, pending orders are deleted and trading stays blocked until the next day.
* **Max drawdown** - static (from the starting balance) or trailing (from the highest equity). The trailing floor can lock at the starting balance, as most firms do. At the floor plus the buffer everything is closed and the account stays locked.
* **Profit target** (optional) - closes everything when equity reaches start + target, so a passed challenge is not given back.
* **Exposure limits** (optional) - maximum total lots and maximum open positions; the newest positions are closed first.
* **Friday close** (optional) - closes everything at a set server time to avoid weekend gaps.
* **Panel and alerts** - equity, today's P/L, daily room left, drawdown floor and room left; phone push notifications.
* **Restart-safe** - the equity peak and the lock are saved per account in Global Variables, so a terminal or VPS restart does not reset the protection.

**Inputs**

* **StartBalance** - challenge starting balance.
* **DailyLossUSD, DailyFromEquity, DayResetHour, DailyBufferUSD** - daily loss rule (check whether your firm measures from balance or equity at the day start).
* **DDMode, MaxDDUSD, LockAtStart, MaxDDBufferUSD** - overall drawdown rule (static or trailing).
* **TargetUSD** - profit target lock (0 = off).
* **MaxOpenLots, MaxOpenPositions** - exposure limits (0 = off).
* **FridayCloseOn, FridayCloseHHMM** - weekend protection (server time).
* **Push, ShowPanel** - notifications and panel.
* **ResetLock** - set to true once when starting a new challenge to clear a saved lock.

**Usage**: attach to any one chart (any symbol, any timeframe) and keep Algo Trading enabled so the EA can close positions. Set the limits slightly tighter than your firm's real limits. It works alongside any other EA or manual trading on the same account.
