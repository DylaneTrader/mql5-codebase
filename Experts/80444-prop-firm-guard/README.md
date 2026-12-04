# Prop Firm Guard

- **Catégorie** : Experts
- **Auteur** : [Hayk Babayan](https://www.mql5.com/en/users/hayk13)
- **Publié** : 2026-12-03T13:45Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80444
- **Fichiers** : `PropFirmGuard.mq5`

> Closes every position before your prop-firm daily or maximum loss limit is reached and keeps the account flat afterwards. Works next to any EA or manual trading. It never opens trades.

## Description

Most funded accounts are not lost to a bad strategy but to one bad day. Prop Firm Guard watches the account equity every second and acts **before** the firm's limit is reached, not after it. It never opens trades, so it can run next to any Expert Advisor or next to manual trading.

![Prop Firm Guard: daily guard, maximum guard and lock](https://c.mql5.com/18/563/prop_firm_guard_diagram__1.png "Prop Firm Guard: daily guard, maximum guard and lock")

### What it does

* **Daily loss guard.** When equity falls to the daily limit minus a safety buffer, it closes all positions, deletes pending orders and keeps the account flat until the firm's next trading day.
* **Maximum loss guard.** Static (initial balance minus the limit) or trailing (highest balance minus the limit; the trailing level stops at the initial balance). When it is hit, the account stays flat until you clear the lock.
* **Profit-target lock** (optional). Closes everything and stops once the target is reached.
* While a lock is active, trades opened later by other Expert Advisors or by hand are closed as well.
* The firm's day can reset at any UTC hour; the broker's server offset is detected automatically.
* Locks survive a terminal restart (they are kept in terminal global variables).
* Optional filters: one magic number only, and/or this chart's symbol only.
* Terminal alert and push notification to the MetaTrader mobile app.

### Inputs

|  |  |
| --- | --- |
| Initial account size | 0 = read the first deposit from the account history |
| Daily loss limit, % | 0 = off. Measured from the initial balance (most firms) or from the balance at the start of the day |
| Maximum loss limit, % | 0 = off. Static or trailing |
| Buffer, % | The guard acts this many percent before a limit, to leave room for slippage (0.5% is a sensible start) |
| Profit lock, % | 0 = off |
| Firm's daily reset, UTC hour | The hour at which your firm starts a new trading day |
| Magic number / this symbol only | -1 = all trades including manual ones |
| Alerts, push, panel | Notifications and the status text on the chart |
| Clear saved locks | Set to true once after an account reset, then back to false |

### How to use

Attach it to ONE chart of the account (any symbol, any timeframe), keep Algo Trading on and enter the limits exactly as your firm states them. Check how your firm measures the daily limit: some use the initial balance, some use the balance or equity at the start of the day. The status line on the chart shows the current guard levels and the room left to each of them.

A guard reduces the damage of a bad day, but it cannot prevent slippage beyond the buffer when the price gaps (for example over a weekend or on major news). Always keep your own risk per trade sensible.
