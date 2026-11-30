# BotWatchdog - phone alerts when your EAs silently stop working

- **Catégorie** : Experts
- **Auteur** : [PROSPRA IQ ENTERPRISES (PTY) LTD](https://www.mql5.com/en/users/istvan-demo)
- **Publié** : 2026-10-30T07:14Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78982
- **Fichiers** : `BotWatchdog.mq5`

> Push notifications when the connection drops, algo trading is switched off, an EA leaves its chart, the account changes, a position has no stop, equity or margin hit a limit - plus a daily heartbeat.

## Description

Automated trading usually fails quietly: the PC sleeps, the terminal loses connection, algo trading is switched off by a profile change, or an EA is removed from its chart. BotWatchdog watches for this and sends a push notification to your phone. It places no trades.

![BotWatchdog alerts on a phone](https://c.mql5.com/18/560/watchdog_alerts__1.png "BotWatchdog alerts on a phone")

**Alerts**

* broker connection lost / restored
* algo trading switched off / on
* a watched EA is missing from every chart (comma list of names)
* the terminal is logged into a different account
* an open position has had no stop-loss for N minutes
* equity is a set % below the day's starting balance
* margin level is below a set %
* daily "all OK" heartbeat at a set hour: if it does not arrive, the PC or terminal is down
* a final alert if BotWatchdog itself is removed

Setup: Tools > Options > Notifications: enable push notifications and enter the MetaQuotes ID from your MetaTrader mobile app. Attach BotWatchdog to any one chart in the terminal that runs your EAs.

Inputs: WatchBots, ExpectedLogin, HeartbeatHour, CheckSeconds, NoStopMinutes, DailyLossPct, MinMarginLevel, AlsoPopupAlert.
