# Position Tool - TradingView-style Long/Short position calculator

- **Catégorie** : Indicators
- **Auteur** : [Oleksandr Duiko](https://www.mql5.com/en/users/sanya0202)
- **Publié** : 2026-11-13T20:21Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79453
- **Fichiers** : `PositionTool.mq5`

> TradingView-style Long/Short position tool for MT5: drag the Entry, Stop and Target lines and get lot size, risk, reward, R:R and margin instantly.

## Description

Position Tool brings the familiar Long/Short Position drawing from TradingView to MetaTrader 5. It draws a target zone and a stop zone on the chart and calculates the correct lot size for your risk, so you can plan a trade visually before you open it.

Drag the Entry, Stop or Target line with the mouse and every number updates instantly: lot size, money at risk, potential reward, reward-to-risk ratio, distance in points and required margin. Profit and loss per lot are taken from OrderCalcProfit(), so the result is correct for any symbol (Forex, metals, indices, crypto CFDs) and any account currency.

![Position Tool on XAUUSD H4](https://c.mql5.com/18/561/position_tool__2.png "Position Tool on XAUUSD H4")

**How to use**

* Attach the indicator to a chart: the tool appears at the current price with a 1 x ATR(14) stop and a 2:1 target.
* Drag the **Entry** line to move the whole tool (price and time). Drag the ends of the Entry line to change the width.
* Drag the **Stop** and **Target** lines to set your levels. If you drag the Target to the other side of the Entry, the tool switches between Long and Short automatically.
* **Long/Short** button mirrors the tool, **Reset** button places it at the current price again.

The lot is rounded down to the symbol's volume step, so the real risk never exceeds your setting. If even the minimum lot is larger than your risk, the tool shows a MIN LOT > RISK warning.

**Inputs**

* Risk mode: % of account or a fixed amount in account currency.
* Risk, % of account / Risk, account currency.
* % is calculated from: Balance or Equity.
* Start as Long, Default reward:risk on reset, Default stop on reset (x ATR(14)), Tool width in bars.
* Colors of the target zone, stop zone, entry line and text, font size.

The tool only draws and calculates; it does not place any orders.
