# Interactive On-Chart Risk Management and Execution Panel

- **Catégorie** : Experts
- **Auteur** : [Jose Alejandro Albornoz Serrano](https://www.mql5.com/en/users/jojoale)
- **Publié** : 2026-08-24T15:59Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76534
- **Fichiers** : `RiskDashboardPanel.mq5`

> An interactive GUI panel for MetaTrader 5 designed for manual traders and quant developers. It automates dynamic position sizing based on exact account equity risk percentage, features one-click order execution (Buy/Sell), instant BreakEven, Close All functionality, and continuous real-time Trailing Stop management.

## Description

![](https://c.mql5.com/18/183/1230261467886.png)

**Interactive On-Chart Risk Management & Execution Panel for MetaTrader 5**

This Expert Advisor provides an intuitive, high-performance Graphical User Interface (GUI) directly on your chart, designed to eliminate manual position-size calculation errors and speed up trade execution under fast market conditions.

**Key Features:**

* **Dynamic Equity-Based Risk Calculator:** Automatically calculates exact lot sizes based on a user-defined risk percentage of the account equity and the active Stop Loss distance in pips.
* **One-Click Order Execution:** Instant **BUY** and **SELL** buttons that automatically attach Stop Loss and Take Profit levels upon order placement.
* **Emergency & Management Tools:**

  + **CLOSE ALL:** Instantly liquidates all open positions associated with the Expert Advisor's Magic Number.
  + **SET BREAKEVEN:** Automatically moves the Stop Loss of all winning positions to entry price to secure risk-free trades.
* **Automated Trailing Stop Engine:** Continuously monitors active trades in real-time, locking in profits as price advances according to custom distance and step parameters.
* **Lightweight GUI:** Built with clean native object functions for fast rendering and zero latency on chart ticks.

**Input Parameters:**

* **InpRiskPercent:** Percentage of equity risked per trade (Default: 1.0% ).
* **InpDefaultSLPips / InpDefaultTPPips:** Default Stop Loss and Take Profit distances in pips.
* **InpUseTrailing / InpTrailingStopPips / InpTrailingStepPips:** Controls for the continuous trailing stop logic.
* **InpPanelX / InpPanelY:** Custom screen coordinates for panel placement.

**How to Use:**

1. Attach the Expert Advisor to any chart.
2. The panel will automatically calculate the optimal lot size based on your equity and default Stop Loss.
3. Click **BUY** or **SELL** to execute trades instantly, or use **SET BREAKEVEN** / **CLOSE ALL** to manage active market exposure with a single click.
