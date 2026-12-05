# Prop Firm Daily Loss and Drawdown Monitor

- **Catégorie** : Indicators
- **Auteur** : [Gilberto Cardona Velez](https://www.mql5.com/en/users/futurostrader)
- **Publié** : 2026-11-22T20:23Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79885
- **Fichiers** : `Lab_Prop_Monitor.mq5`

> Free panel indicator for funded / prop-firm accounts: shows the room left before the daily loss limit and the static maximum drawdown, and alerts when you get close. Monitor only: it never opens, closes or blocks trades.

## Description

![](https://c.mql5.com/18/562/prop_monitor_mt5.png)This indicator answers one question at a glance for traders on funded / prop-firm accounts: how much can I still lose today, and in total, before I break a rule?

### What it shows

* Equity and today's profit or loss.
* Daily loss limit: money left and % of the limit already used.
* Maximum drawdown (static, measured from the initial balance): money left, % used and the equity floor.
* A status line: OK, WARNING (close to a limit) or LIMIT REACHED.

### How it works

* It is an indicator, so it can stay on the same chart as any Expert Advisor.
* When it is added in the middle of the day, it rebuilds the balance at the start of the day from the deals closed today (profit, swap, commission and fee; deposits and withdrawals are skipped).
* The day start and the alert flags are kept in terminal global variables keyed by account login, so they survive a restart or a timeframe change.
* It alerts once when the warning level is passed (70% of a limit by default) and once when a limit is reached.

### Limitations

* It is a monitor only: it never opens, closes or blocks trades, and a price gap can take an account through a limit before anyone can react.
* The daily reference is the balance at the day start (rebuilt from history) on the first run of the day, and the higher of balance and equity at the rollover while the indicator is running. Firms measure their limits in different ways: check your own rules.
* The day change is detected with TimeCurrent(), so after a weekend it happens on the first tick received by the terminal.

### Inputs

* Initial account size (0 = current balance on first run)
* Daily loss limit, % of the initial balance (0 = off)
* Max drawdown, static, % of the initial balance (0 = off)
* Daily reset hour (server time)
* Warn when this % of a limit is used
* Show alerts
* Panel X / Y position

Not financial advice. Past results do not guarantee future results.
