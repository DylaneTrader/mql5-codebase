# Lot Sentinel – drag one stop line, get the exact lot size on any symbol

- **Catégorie** : Indicators
- **Auteur** : [Yuya Nakamura](https://www.mql5.com/en/users/yuyanakamura)
- **Publié** : 2026-12-06T11:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80382
- **Fichiers** : `LotSentinel.mq5`

> Lot Sentinel shows the exact lot size for the stop loss you drag on the chart. Drag one red line to your stop level: the panel instantly shows the position size for your risk (% of balance, % of equity or a fixed amount), the actual risk after rounding, and a take-profit level at your reward ratio. The loss per lot uses the broker's own tick size and tick value, so it is accurate on forex, gold, indices, stocks and crypto. The lot is always rounded down, so the real risk never exceeds your setting. The indicator never opens or modifies trades.

## Description

Lot Sentinel guards your lot size. Drag one stop line on the chart and the panel shows the exact lot (position size) for the money you are willing to risk. It works on any symbol: forex, gold, indices, stocks and crypto.

The idea is simple: the stop loss decides the lot, not the other way round. Place the stop where the chart says it belongs, and Lot Sentinel tells you how big the position can be.

![Lot Sentinel on XAUUSD H1 (BUY)](https://c.mql5.com/18/563/lotsentinel_XAUUSD__2.png)

How to use

1. Attach the indicator to any chart. A red stop line appears below the price.

2. Drag the line to your stop loss level. Below the price means BUY, above the price means SELL.

3. Read the panel: position size, entry, stop distance in points, take profit, your risk and the actual risk after rounding.

How to read the panel

- POSITION SIZE: the lot to open, already rounded down to the broker's volume step.

- ACTUAL RISK: the money you lose at the stop with that lot. Rounding down means it never exceeds your setting.

- RISK USED bar: the share of your allowed risk actually used. It turns amber with a warning when even the minimum lot is above your risk.

- TAKE PROFIT: the level at your reward ratio (for example 2.0R), also drawn as a dotted line.

Why it is accurate on every symbol

The loss per lot is calculated from SYMBOL\_TRADE\_TICK\_SIZE and SYMBOL\_TRADE\_TICK\_VALUE\_LOSS. This is the broker's own profit calculation, so the result is correct whatever the contract size, tick size or quote currency of the symbol.

Inputs

- Risk mode: % of balance, % of equity, or a fixed amount in the account currency

- Risk %: used in the two percent modes (default 1.0)

- Risk amount: used in the fixed mode (default 100)

- Initial stop distance: where the stop line is placed when the indicator starts, in points (default 300)

- Reward ratio: take profit = stop distance x ratio; 0 hides the take profit (default 2.0)

- Panel corner and font size

- Accent, BUY, SELL and stop line colors

The indicator never opens, closes or modifies trades.
