# Break-even and Trailing Stop Manager

- **Catégorie** : Experts
- **Auteur** : [Gunay Guleryuz](https://www.mql5.com/en/users/gunay389)
- **Publié** : 2026-12-04T10:54Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80492
- **Fichiers** : `BreakevenTrailingManager.mq5`

> Moves the stop loss to break-even (with locked profit) and trails it by a fixed distance or an ATR multiple. Never opens or closes trades, the stop loss only moves forward.

## Description

### **Attach it to a chart and it manages the stop loss of existing positions: your manual trades or trades opened by any other EA.**

Break-even:

- When profit reaches X points, SL moves to entry plus Y points of locked profit.

Trailing stop:

- Fixed distance in points, or ATR multiple (ATR period and timeframe selectable; ATR of the last closed bar is used, so the value does not jump within the bar).

- Starts only after a chosen profit in points.

Safety rules:

- SL only moves forward, never back, and only by at least the "minimum SL step" (fewer modification requests to the broker).

- Respects the broker's stop level and freeze level.

- Does not send requests while the symbol's trading session is closed (daily break, weekend).

- If the broker rejects a modification, that ticket is paused for a set number of seconds instead of flooding the log and the server.

- The existing take profit is kept.

Filters:

- Chart symbol only, or all symbols.

- Magic number: -1 = all, 0 = manual trades only, or a specific EA.

Tested in the Strategy Tester on XAUUSD and EURUSD (2 months, M5): thousands of stop loss modifications, none moved backwards.

![Breakeven Trailing Manager](https://c.mql5.com/18/563/BreakevenTrailingManager_screenshot.png "Breakeven Trailing Manager")
