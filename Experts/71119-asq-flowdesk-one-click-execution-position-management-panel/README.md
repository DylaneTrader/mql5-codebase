# ASQ FlowDesk One Click Execution Position Management Panel

- **Catégorie** : Experts
- **Auteur** : [Muharrem Rogova](https://www.mql5.com/en/users/robin2.0)
- **Publié** : 2026-03-28T06:54Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/71119
- **Fichiers** : `ASQ_FlowDesk.mq5`

> ASQ FlowDesk is a streamlined trading panel for MetaTrader 5 that provides one-click order execution, scaled take-profit exits, adaptive trailing stops, auto-breakeven, and a live analytics dashboard all from a clean on-chart GUI.

## Description

## M1

## Features

* **One-click LONG / SHORT** market execution
* **Pending orders**: Buy Limit, Sell Limit, Buy Stop, Sell Stop
* **3 position sizing modes**: manual lots, % of equity, or fixed cash risk
* **Scaled exits** with 3 take-profit targets (T1 / T2 / T3) — configurable close fractions
* **4 trailing methods**: disabled, fixed distance, ATR-adaptive, prior-bar structure
* **Auto-breakeven**: moves SL to entry + cushion after X points in profit
* **Position management**: Flatten All, Close Long, Close Short, Cancel Pendings, Lock Entry
* **Live analytics panel**: spread, positions, exposure, P&L, targets, trail status

## Installation

1. Copy ASQ\_FlowDesk.mq5 to your MQL5/Experts/ folder
2. Compile in MetaEditor or restart MetaTrader 5
3. Drag onto any chart and enable **Allow Algo Trading**
4. The panel appears on-chart immediately

![M2](https://c.mql5.com/18/178/Market_Screenshot_2.png "M2")

## How to Use

1. **Set your risk** — Choose Sizing Method (% equity recommended), set Risk Percent (default 1%)
2. **Set exit levels** — Stop Loss (200 pts), Target 1 (150 pts), Target 2 (300 pts), Target 3 (500 pts)
3. **Execute** — Click **LONG** (green) or **SHORT** (red) for a market order
4. **Pending orders** — Use the Buy/Sell Limit/Stop buttons for limit or stop entries
5. **Flatten** — Click **FLATTEN ALL** to close all positions and pending orders at once
6. Trail style and auto-breakeven work automatically once configured

## Key Parameters

| Parameter | Default | Description |
| --- | --- | --- |
| Sizing Method | % of Equity | Manual lots / % of equity / Fixed cash |
| Risk Percent | 1.0% | Percentage of equity risked per trade |
| Stop Loss | 200 pts | Default stop-loss distance in points |
| Target 1 / 2 / 3 | 150 / 300 / 500 pts | Scaled take-profit levels |
| T1 / T2 / T3 Close % | 40% / 30% / 100% | Fraction of position closed at each target |
| Trail Style | ATR Adaptive | Off / Fixed / ATR-based / Structure |
| Trail ATR Length | 14 bars | ATR lookback for adaptive trailing |
| Trail ATR Scale | 1.5× | ATR multiplier for trail distance |
| Auto Breakeven | On | Triggers at 100 pts profit, 5 pts cushion |
| Pending Gap | 100 pts | Distance from current price for pending orders |
