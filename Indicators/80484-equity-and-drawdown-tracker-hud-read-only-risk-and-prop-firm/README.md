# Equity and Drawdown Tracker HUD - Read-Only Risk and Prop Firm Monitor

- **Catégorie** : Indicators
- **Auteur** : [Sathit Manichot](https://www.mql5.com/en/users/hook007)
- **Publié** : 2026-12-07T03:23Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80484
- **Fichiers** : `Equity_DD_Tracker_HUD.mq5`

> Equity & Drawdown Tracker HUD is a strictly read-only account risk dashboard built for Prop Firm evaluations and disciplined portfolio traders. It never opens, modifies, or closes orders.

## Description

![](https://c.mql5.com/18/563/equity_dd_hud.png)

Equity & Drawdown Tracker HUD is a strictly read-only account risk dashboard built for Prop Firm evaluations and disciplined portfolio traders. It never opens, modifies, or closes orders.

**Key Features:**

* Persistent Peak Equity & Real-Time Drawdown %: tracks live Equity against stored Peak Equity (saved per account login in terminal GlobalVariables) and displays both current DD% and session Max DD%.
* Accurate Daily PnL %: sums today's closed deals (profit + swap + commission + fee, excluding balance deposits/withdrawals) plus live floating PnL to show exact net daily performance.
* Color-Coded Risk Zones: automatically shifts from green (Safe) to yellow (Caution) to red (Critical) based on configurable Daily Loss and Equity Drawdown thresholds.
* Live Exposure Summary: displays open positions, pending orders, margin used, and margin level % in one compact corner panel.

**Parameters:**

* InpDailyLossWarnPct: Daily loss warning threshold (%).
* InpDDWarnPct / InpDDHardPct: Caution and Critical drawdown thresholds (%).
* InpResetPeakNow: Set to true once to reset the stored peak equity for the current account.
