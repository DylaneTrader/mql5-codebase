# Daily Loss Limit Guard - close all and stay flat after the daily limit

- **Catégorie** : Experts
- **Auteur** : [Saad Ferdi](https://www.mql5.com/en/users/saadbig02)
- **Publié** : 2026-11-26T07:42Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79996
- **Fichiers** : `Daily_Loss_Limit_Guard.mq5`

> A simple account guard: once the day's loss (equity against the balance at the start of the day) reaches your limit, it closes all positions, deletes pending orders and keeps the account flat until the next day. Works on manual trades and on any EA. Never opens trades.

## Description

**Daily Loss Limit Guard** is a small Expert Advisor that enforces one rule: *no more than X% lost in a day*. It is useful for prop-firm challenges and for anyone who wants a hard stop after a bad day.

It watches the whole account (all symbols, manual trades and trades from any other EA) and never opens a trade itself.

![](https://c.mql5.com/18/562/daily_loss_guard_diagram.png)

### How it works

* At the daily reset hour (broker server time) it records the balance as the day-start balance.
* Today's loss = day-start balance minus current equity, so open (floating) losses count too.
* When the loss reaches the limit minus a buffer (10% of the limit by default), it closes every position and deletes every pending order.
* For the rest of the day the account is kept flat: any new position, manual or from another EA, is closed at once. The lock ends at the next daily reset.
* The day-start balance and the lock are saved in terminal global variables, so a terminal restart does not reset them.
* Two status lines on the chart show OK or LOCKED, today's result, the limit and the day-start balance.

### Inputs

* **InpLimitPct** (3.0) - daily loss limit in % of the day-start balance.
* **InpLimitMoney** (0) - a fixed daily limit in account currency; overrides the % when above 0.
* **InpResetHour** (0) - hour of the daily reset, server time.
* **InpBufferPct** (10) - act this % of the limit before the limit, to leave room for slippage while closing.
* **InpAlert** (true) - pop-up alert when the limit is reached.

### Notes

* Attach it to one chart only and allow Algo Trading. It can only act while the terminal is running.
* Prop firms measure the daily loss in different ways; check your firm's rules before relying on it.
* The picture is an illustration of the rule.
* A version with max loss (static or trailing), a daily profit lock, push alerts and a full panel is available in the Market as Prop Shield Drawdown Guard.
