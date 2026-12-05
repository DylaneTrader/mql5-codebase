# Prop Firm Risk Headroom Monitor

- **Catégorie** : Indicators
- **Auteur** : [Luke John Smith](https://www.mql5.com/en/users/market-)
- **Publié** : 2026-12-04T15:58Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80508
- **Fichiers** : `MQLXpert_Prop_Firm_Risk_Headroom_Monitor.mq5`

> Account-wide MT5 prop firm risk monitor that tracks daily and maximum loss headroom, current stop-loss exposure, projected equity and remaining risk capacity.

## Description

The Prop Firm Risk Headroom Monitor is an account-wide MQL5 indicator designed to help traders monitor current and projected risk against configurable prop-firm loss limits.

Unlike a simple drawdown display, the indicator also analyses the risk attached to existing stop losses and pending orders. This makes it possible to see not only the current account condition, but also what could happen if all monitored stop losses were reached.

The dashboard displays:

• Balance and equity  
• Initial account balance  
• Today's closed profit/loss  
• Current floating profit/loss  
• Daily loss limit, used amount and remaining headroom  
• Maximum loss limit, used amount and remaining headroom  
• Current open-position risk to stop loss  
• Pending-order risk to stop loss  
• Number of positions and pending orders without stop losses  
• Projected equity if all configured stop losses are reached  
• Projected daily-loss headroom  
• Projected maximum-loss headroom  
• Safe remaining risk capacity  
• SAFE, WARNING, OVEREXPOSED or LIMIT BREACHED status

If an open position or monitored pending order has no stop loss, the projected values are displayed as UNKNOWN because the total downside exposure cannot be calculated reliably.

The indicator can optionally generate popup and push notifications when the risk status changes.

The configurable inputs include the initial account balance, daily loss percentage, maximum loss percentage, broker-server reset hour, warning threshold, pending-order inclusion, commission and swap inclusion, alert options and dashboard settings.

The monitor is account-wide and evaluates positions across all symbols rather than only the chart symbol.

Prop-firm rules differ between firms and account types. The configured percentages, initial balance and reset hour should therefore be set to match the rules of the account being monitored.

The indicator is display-only. It does not open, modify or close trades.

![](https://c.mql5.com/18/563/Prop_Firm_Risk_Headroom_Monitor_SAFE_750.png)

![](https://c.mql5.com/18/563/Prop_Firm_Risk_Headroom_Monitor_WARNING_750.png)

![](https://c.mql5.com/18/563/Prop_Firm_Risk_Headroom_Monitor_OVEREXPOSED_750.png)

**Developed by MQLXpert**  
**Code for Traders. By Traders.**
