# G7 Pro Trade Manager and Prop Firm Equity Protector Auto-BE Trailing Stop 1-Click HUD)

- **Catégorie** : Experts
- **Auteur** : [Sophea Khin](https://www.mql5.com/en/users/khinsophea)
- **Publié** : 2026-11-07T14:54Z
- **Mis à jour** : 2026-11-20T07:33Z
- **Source** : https://www.mql5.com/en/code/79265
- **Fichiers** : `G7_Trade_Manager_Prop_Guard.mq5`

> G7 Pro Trade Manager & Prop Firm Equity Protector is a professional on-chart trading assistant for manual traders and prop firm accounts (FTMO, FundedNext, The5ers). It features a clean obsidian HUD dashboard directly on the MT5 chart with 1-click execution, automated breakeven shield, dynamic trailing stop, and a daily loss circuit breaker to protect your funded account. Compatible with all pairs and accounts.

## Description

![G7 Pro Trade Manager and Prop Firm Equity Protector Auto-BE Trailing Stop 1-Click HUD)](https://c.mql5.com/18/561/G7_Trade_Manager_Screenshot_750x500__1.png "G7 Pro Trade Manager and Prop Firm Equity Protector Auto-BE Trailing Stop 1-Click HUD)")

G7 Pro Trade Manager and Prop Firm Equity Protector is an on-chart trading utility designed for manual traders, Gold scalpers, and prop firm traders.

Featuring a dark-mode HUD directly on the MetaTrader 5 chart, it streamlines trade execution and enforces automated risk discipline.

**Key Capabilities**

1. One-Click Fast Execution BUY and SELL: Instant market entry with pre-configured Stop Loss and Take Profit in pips. Interactive Lot Sizer: Adjust your lot size (+ / -) directly on the chart without opening EA properties.
2. Auto Breakeven Shield Automatically detects profitable trades. Once price advances past your trigger distance (for example, +15 pips), the stop loss moves to Entry + Lock Pips (for example, +3 pips) to protect the trade.
3. Dynamic Trailing Stop Automatically trails behind price once activation distance is reached, locking in gains during strong trends.
4. Prop Firm Daily Drawdown Circuit Breaker Designed specifically for funded accounts and challenge phases. Real-time monitoring of today's initial starting balance vs. live equity. If daily net drawdown exceeds your set limit (for example, -4.0%), the system immediately closes all open positions and locks trading for the remainder of the day.
5. Rapid Emergency Controls BREAKEVEN ALL: Moves Stop Loss to breakeven for all winning positions immediately. CLOSE 50%: Closes half the volume on all open positions with a single click. CLOSE PROFIT: Closes only positions currently in profit while letting runners continue. CLOSE ALL: Closes all open positions instantly.

**Input Parameters Guide**

* Default Order Lot Size: Initial lot size for one-click orders (default: 0.01). Default Stop Loss (Pips): Initial protective SL in pips (default: 25.0).
* Default Take Profit (Pips): Target TP in pips (default: 50.0).
* Magic Number: Set to 0 to manage all manual trades across the terminal, or enter a specific Magic Number. Manage Current Symbol Only: True manages the current chart pair; False manages the portfolio.
* Enable Auto Breakeven Shield: Enables automatic breakeven stop loss movement.
* Breakeven Activation (Pips): Profit required to trigger breakeven (default: 15.0).
* Locked Profit Pips: Guaranteed profit locked above entry price (default: 3.0).
* Enable Dynamic Trailing Stop: Activates dynamic trailing stop (default: true).
* Trailing Start Activation (Pips): Distance before trailing starts (default: 20.0).
* Trailing Distance Behind Price (Pips): Trailing buffer distance (default: 15.0).
* Enable Prop Firm Daily DD Shield: Activates the daily loss circuit breaker for funded accounts.
* Max Daily Loss %: Daily drawdown limit (default: 4.0%). Max Daily Target %: Daily profit goal lock (default: 8.0%).
* Auto Close All On DD Breach: Automatically closes all positions when the limit is reached.

**Recommended Usage**

* Attach to any chart (XAUUSD, EURUSD, GBPUSD, US30, BTCUSD).
* Works across all timeframes (M1, M5, M15, H1).
* Compatible with both Hedging and Netting accounts.
