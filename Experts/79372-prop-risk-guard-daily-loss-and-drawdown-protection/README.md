# Prop Risk Guard - daily loss and drawdown protection

- **Catégorie** : Experts
- **Auteur** : [OBAFEMI BABATUNDE DESMOND Obafemi](https://www.mql5.com/en/users/478847)
- **Publié** : 2026-11-11T19:50Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79372
- **Fichiers** : `Prop_Risk_Guard.mq5`

> Protects your account from a prop-firm rule breach: daily loss limit, max drawdown (static or trailing) and profit-target lock. On a breach it closes all positions and pending orders, then blocks new trades until the lock resets.

## Description

Prop Risk Guard watches the whole account (or one symbol or magic number) and acts as soon as a risk limit is reached. It closes all positions, deletes pending orders and then closes any new trade until the lock resets. It works with any Expert Advisor and with manual trading.

![Daily loss limit reached: everything closed, account locked until the next day](https://c.mql5.com/18/561/prop_risk_guard_locked__1.png "Daily loss limit reached: everything closed, account locked until the next day")

How it works

Daily loss limit: today's closed plus floating profit/loss of the protected trades is compared with the day's starting balance, equity or the higher of the two. The day starts at the server hour you choose, so it can match your prop firm's rules.

Max drawdown: equity is compared with the starting balance (static) or with the highest equity reached (trailing). Profit target (optional): when it is reached, everything is closed and the account is locked to keep the profit.

A warning alert is sent when a set share of a limit is used. A safety buffer can make the guard act a little before the real limit, because fast markets can move between two checks. The daily lock resets at the next day start; the drawdown and target locks stay on until you enter a new starting balance. The state is kept in terminal global variables, so it survives a terminal or VPS restart.

Inputs

Daily loss limit: on/off, given as percent or money, the limit value, measured from the day's starting balance, equity or the higher of the two, and the server hour when the day starts.

Max drawdown: on/off, percent or money, the limit value, static or trailing, and the account starting balance (0 = the balance when the EA is attached).

Profit target: on/off, percent or money, and the target value. Protection: protect the whole account, this chart's symbol or one magic number; warning level in % of a limit; safety buffer in %; maximum slippage when closing.

Panel and alerts: show the panel, its corner and offsets, popup alerts and push notifications. Strategy Tester: demo mode opens random, deliberately risky trades (tester only) so you can watch the guard warn, close everything and lock.

Usage

Attach the EA to one chart of any symbol and timeframe, and keep Algo Trading enabled so it is allowed to close trades. Run it on a VPS so the account is protected all the time. The guard never opens trades on a real account. In a very fast market or on a price gap the final loss can be a little larger than the limit, so use the safety buffer to leave room.
