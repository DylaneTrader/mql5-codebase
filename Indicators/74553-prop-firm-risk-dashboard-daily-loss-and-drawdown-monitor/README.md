# Prop Firm Risk Dashboard - daily loss and drawdown monitor

- **Catégorie** : Indicators
- **Auteur** : [Dror Munk](https://www.mql5.com/en/users/dmck)
- **Publié** : 2026-07-01T19:29Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/74553
- **Fichiers** : `PropFirmRiskDashboard.mq5`

> A read-only on-chart panel that tracks your account against a daily-loss limit and a max-drawdown limit, with color-coded OK / WARNING / DANGER status. Monitoring only - it does not place, modify or close any orders.

## Description

![]()  
Prop Firm Risk Dashboard is a lightweight, read-only panel that helps you stay within prop-firm risk limits. Attach it to any one chart and it watches the whole account.

It shows - and color- codes green, orange, red as you approach a limit - your balance and equity, floating P/L, today's P/L (equity change since the start of the trading day), the daily loss used as a percent of a configurable daily-loss limit, the max drawdown used as a percent of a configurable max-drawdown limit (measured from a configurable starting balance), and the margin level.

![Prop-Firm Risk Dashboard panel](https://c.mql5.com/18/181/PropFirmRiskDashboard_screenshot__1.png "Prop-Firm Risk Dashboard panel")

Inputs let you set the daily-loss percent limit, the max-drawdown percent limit, the starting balance (0 = use the current balance), the warning and danger thresholds, and the panel's corner, offsets, font, colors and background.

The day's starting equity is stored in a terminal global variable, so today's P/L stays correct across chart reloads and terminal restarts.

This is a monitoring tool only - it does not place, modify or close any orders. It works on any symbol and timeframe.
