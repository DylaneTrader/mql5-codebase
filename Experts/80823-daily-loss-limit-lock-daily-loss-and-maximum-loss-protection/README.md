# Daily Loss Limit Lock - daily loss and maximum loss protection

- **Catégorie** : Experts
- **Auteur** : [Dusan Djermanovic](https://www.mql5.com/en/users/pveliki)
- **Publié** : 2026-12-11T12:10Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80823
- **Fichiers** : `SpectarDailyLossLimitLock.mq5`

> An Expert Advisor that applies a daily loss limit you type yourself. When today's loss (closed plus floating, counted from the broker's server-day start) reaches the limit, it closes positions at market price, deletes pending orders and blocks new trades until the next daily reset. The lock survives an EA or terminal restart. Optional maximum loss lock, static or trailing.

## Description

![](https://c.mql5.com/18/564/daily_loss_limit_lock.png)How it works

- At the day reset (broker server time) the EA records the base: start-of-day balance by default.

- Today's loss = closed P/L of the day, plus floating P/L of open positions when that option is on (prop-firm style). Deposits and withdrawals made today can be ignored.

- When the loss reaches your limit (money or percent of the base, with an optional small safety buffer that acts earlier), the EA closes positions at market price, deletes pending orders and stores the lock in terminal global variables, so a restart on the same day keeps it.

- While locked, any new position is closed. The lock clears at the next day reset.

- Optional maximum loss lock: a static equity floor in money, or a floor that trails the peak balance or equity by a fixed amount and can stop rising at a level you set. This lock does not clear at the day reset; it is cleared by an input.

- The EA does not open trades on live or demo accounts. In the Strategy Tester only, an optional input opens demo trades so the lock can be seen.

Inputs

- Daily loss limit in money and/or percent of the base; base for the percent limit.

- Safety buffer (% of base); day reset hour in server time (0 = midnight).

- Include floating P/L; ignore today's deposits and withdrawals.

- Close all positions on lock; magic filter (0 = all positions on all symbols); maximum slippage; retries.

- Maximum loss lock: off, static floor or trailing; peak measured on balance or equity.

- On-chart panel, alert on lock, optional PNG card saved to MQL5/Files (no account data on it).

Code notes

- Server time comes from TimeTradeServer(); history is read with HistorySelect for the current day.

- Positions are closed with OrderSend (TRADE\_ACTION\_DEAL) and pending orders removed with TRADE\_ACTION\_REMOVE, each with a configurable number of retries for busy or requote replies.

- Global variables use a prefix with the account login, so different accounts do not interfere.

Limitations

- Works only while MetaTrader 5 is running and connected.

- A market close can slip: a gap or fast move can carry the loss beyond the limit before positions are closed, so position size still matters.

- Rule sets differ (balance or equity, reset time); check your own rules.

- Test on a demo account first, including one deliberate lock.

Not financial advice.
