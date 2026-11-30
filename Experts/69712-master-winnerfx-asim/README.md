# MASTER-WINNERFX-Asim

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2026-02-21T04:06Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/69712
- **Fichiers** : `EA.mq5`

> Trend based grid Expert Advisor for MetaTrader 5 using EMA and RSI indicators. Dynamic lot size is calculated from account balance with minimum and maximum lot protection. Initial trade opens when price confirms trend direction relative to EMA and RSI levels. Grid orders are added at fixed point distance using controlled multiplier. All trades are managed as a basket and closed at defined profit target or maximum loss level. Includes optional news hour pause and market close filter. No DLL or external services required.

## Description

MASTER-WINNERFX-Asim is an automated trading system designed for trend-based grid execution with dynamic money management.

The Expert Advisor combines EMA trend filtering and RSI momentum confirmation to identify high-probability trade entries. It opens the first position only when trend and momentum conditions align. If the market moves against the position, the EA applies controlled grid progression using a conservative multiplier.

Lot size is calculated dynamically based on account balance (LotPer1000 model), ensuring proportional exposure as the account grows. Safety limits such as minimum lot, maximum lot cap, and maximum floating loss protection are built-in.

All open positions are managed as a basket and automatically closed when the defined TargetProfit is reached or when MaxRisk drawdown level is hit.

Additional protection features include:

* Optional trading pause during predefined news hour (UTC based)
* Market close hour filter to avoid rollover volatility
* Magic Number isolation for multi-EA usage
* Fully automated execution (no manual intervention required)

This Expert Advisor does not use external DLL files and works only with standard MT5 indicators (EMA and RSI).

Recommended for disciplined traders who understand grid-based systems and proper risk control.  
  
 [![BTCUSD](https://c.mql5.com/18/177/Results_in_15MIn_Chart_BTCUSD_2023-2024-5__1.png "BTCUSD")](https://c.mql5.com/18/177/Results_in_15MIn_Chart_BTCUSD_2023-2024-5.png "https://c.mql5.com/18/177/Results_in_15MIn_Chart_BTCUSD_2023-2024-5.png") [![XAUUSD](https://c.mql5.com/18/177/Results_in_15MIn_Chart_XAUUSD_2023-2024-5__1.png "XAUUSD")](https://c.mql5.com/18/177/Results_in_15MIn_Chart_XAUUSD_2023-2024-5.png "https://c.mql5.com/18/177/Results_in_15MIn_Chart_XAUUSD_2023-2024-5.png")
