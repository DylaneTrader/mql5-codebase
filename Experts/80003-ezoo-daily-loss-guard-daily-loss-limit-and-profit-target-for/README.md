# EzoO Daily Loss Guard - daily loss limit and profit target for the whole account

- **Catégorie** : Experts
- **Auteur** : [Vinay Saini](https://www.mql5.com/en/users/ezoobots)
- **Publié** : 2026-11-24T12:56Z
- **Mis à jour** : 2026-11-24T14:32Z
- **Source** : https://www.mql5.com/en/code/80003
- **Fichiers** : `EzoO_Daily_Loss_Guard.mq5`

> Daily loss limit and daily profit target for the whole account (prop firm style). When a limit is hit it closes positions, deletes pending orders and keeps the account flat until the next daily reset.

## Description

![](https://c.mql5.com/18/562/daily_loss_guard.png)

EzoO Daily Loss Guard protects the account from a bad day. It is useful for prop firm challenges with a daily drawdown rule, and for anyone who wants to stop trading after losing a fixed amount in one day.

At the start of each day the EA stores the day start value (balance, equity, or the higher of the two, as most prop firms use). During the day it compares the current equity with that value, so open (floating) losses are counted too.

When today's loss reaches the limit (in % or money), or today's profit reaches the optional target, the EA:

- closes the positions (all symbols or only the chart symbol, with an optional magic number filter),

- deletes pending orders (optional),

- keeps closing any new trade until the next daily reset (optional), so another EA or a manual trade cannot continue losing,

- sends an alert and an optional push notification.

The day start value and the "limit hit" state are saved in terminal global variables, so a restart of the terminal does not reset the day. The reset hour is set in server time. A small panel shows the day start value, today's P/L, the limits and the status.

Inputs: limit type (% or money), daily loss limit, daily profit target, day start value, reset hour, close all symbols, magic filter, delete pending orders, block until reset, alert, push notification.

The EA never opens trades. Note: deposits and withdrawals during the day change equity and are counted as profit or loss.
