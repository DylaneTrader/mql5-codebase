# Position Size Calculator

- **Catégorie** : Indicators
- **Auteur** : [John John Gutierrez Vivas](https://www.mql5.com/en/users/saintseiyarez-gmail)
- **Publié** : 2026-12-08T12:34Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79296
- **Fichiers** : `PositionSizeCalculator.mq5`

> Drag the entry, stop-loss and take-profit lines to calculate the exact lot size for your risk, with risk/reward, money at risk, profit at target and required margin displayed in a modern panel.

## Description

## Position Size Calculator - User Guide

The Position Size Calculator tells you the exact lot size to trade for your chosen level of risk. You place three lines on the chart (entry, stop loss and take profit), drag them to your desired positions, and the panel displays the lot size, the capital at risk, the potential profit, the risk/reward ratio and the required margin. It works for forex, gold, indices and CFDs as it utilises the real tick value of each instrument.

[![](https://c.mql5.com/18/561/Captura_de_pantalla_2026-11-08_010303__1.png)](https://c.mql5.com/18/561/Captura_de_pantalla_2026-11-08_010303.png "https://c.mql5.com/18/561/Captura_de_pantalla_2026-11-08_010303.png")

### 1. Installation

1. Download **PositionSizeCalculator.mq5** and copy it to **MQL5\Indicators** (in MetaTrader 5: File > Open Data Folder).
2. Open it in MetaEditor and press **F7** to compile, or restart MetaTrader 5.
3. In the Navigator, drag **PositionSizeCalculator** onto any chart.

### 2. Quick start

1. Attach the indicator. Three lines will appear around the current price: entry (grey), stop loss (red) and take profit (green).
2. Drag the **stop-loss** line to the point where your trading idea would go wrong, and the **take-profit** line to your target.
3. Read the **lot size** in the panel and use it in your order.

### 3. The lines

* **Buy or sell:** a stop loss below the entry line indicates a buy; above it indicates a sell. The panel displays ‘BUY’ or ‘SELL’ in the header.
* **Market entry:** by default, the entry line follows the market price (Ask for a buy, Bid for a sell). The panel displays **MARKET**.
* **Pending entry:** drag the entry line to set a limit or stop order. The panel displays **PENDING** and the entry remains where you placed it.
* **Selecting a line:** the lines are selected as soon as they appear, so you can drag them straight away. If a line is not selected, double-click it.
* **Changing the timeframe** preserves your lines. Each symbol has its own lines.

### 4. The panel

![](https://c.mql5.com/18/561/PositionSizeCalculator_preview.png)

* **Header:** symbol, timeframe and trade side. Drag the header to move the panel. The **-** button minimises it; when minimised, it still shows the side and the lot.
* **Lot size:** the lot size for your risk, rounded down to the broker’s lot increment, showing the minimum lot size and the increment below it.
* **Risk:** your current risk, with  **‘-’** and  **‘+’** buttons to adjust it without opening the input fields. Below this, the same risk expressed in monetary terms.
* **Risk : Reward:** the ratio between the stop and the target. The red and green bar shows this at a glance.
* **Levels:** entry, stop-loss and take-profit prices, along with their distance in pips (points on instruments such as gold or indices).
* **Loss at stop / Profit at target:** what you lose if the stop is triggered and what you make when the target is reached, with the lot size shown in the panel and commission included.
* **Margin:** the margin required for the lot and the proportion of your free margin it utilises.
* **Spread:** current spread in points.
* **Reset lines:** resets the three lines to their positions around the current price and returns the entry to the market.
* **Flip to sell / Flip to buy:** moves the stop loss and take profit to the opposite side of the entry, maintaining the same distances.

### 5. Inputs

| Input | What it does | Default |
| --- | --- | --- |
| Risk based on | % of balance, % of equity or a fixed amount of money. | % of balance |
| Risk % | Risk per trade when using a percentage. | 1.0 |
| Fixed monetary risk | Risk per trade in account currency when using a fixed amount. | 50 |
| Increment of the - / + buttons | How much each click changes the risk percentage. With fixed money, each click represents 10 per cent of the amount. | 0.25 |
| Commission per lot, round turn | Your broker’s commission for opening and closing 1 lot. This is added to the risk, so the lot size is slightly smaller. | 0 |
| First stop distance (x ATR) | The point at which the stop-loss line first appears, expressed as a multiple of the ATR(14). | 1.5 |
| First take-profit (x stop distance) | Where the take-profit line first appears. | 2.0 |
| Entry / Stop loss / Take profit line | Line colours. | Grey / red / green |
| Text next to the lines | Displays pips, value and lot size next to each line. | false |
| Panel side | Left or right side of the chart. | Right |
| Distance from the side / top (px) | Starting position of the panel. | 12 / 30 |
| Panel size | Makes the panel larger or smaller (1.2 or 1.5 for high-resolution screens). | 1.0 |

### 6. Messages in the panel

| Message | What to do |
| --- | --- |
| Move the stop loss away from the entry | The stop loss is at the entry point. Drag it up or down. |
| No data from the broker: check the connection | The terminal cannot retrieve the tick value. Check that you are connected to your trading account. |
| Balance is zero: log in or use fixed money risk | There is no account balance to calculate a percentage. Log in, or set ‘Risk based on’ to a fixed amount. |
| Below the minimum lot size: the actual risk is higher | Your risk is too small for this stop. The panel uses the minimum lot size and displays the actual loss. Use a tighter stop or increase your risk. |
| The take profit is on the wrong side | Move the take profit to the opposite side of the entry, or use Flip. |
| Insufficient free margin for this lot | Reduce the risk or use a wider stop. |

### 7. Tips

* Always set the stop loss first, in case your trade idea turns out to be wrong. Then let the calculator work out the lot size for you. Never move the stop loss just to trade a larger lot.
* Use ‘% of equity’ if you usually have open trades, so that the risk reflects your actual account value.
* If your broker charges commission, enter “Commission per lot” so that the loss shown is the actual loss.
* The lot size is always rounded down, so the actual risk is never higher than the level you set (except when the minimum lot size is used).

*by Ultimate Trading*
