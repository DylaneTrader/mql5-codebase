# Pending Order Inspector MT5

- **Catégorie** : Indicators
- **Auteur** : [Erdem Mumin Kaynak](https://www.mql5.com/en/users/erdemmmkaynak)
- **Publié** : 2026-09-05T16:32Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76982
- **Fichiers** : `PendingOrderInspector.mq5`

> Read-only panel that checks a BUY STOP or SELL STOP against the symbol contract before you send it: price tick grid, volume minimum/step/maximum, stop distances and order permissions. It never sends, changes or suggests anything.

## Description

**Pending Order Inspector MT5** is a read-only indicator. It checks a proposed **BUY\_STOP** or **SELL\_STOP** on the current chart symbol and shows, rule by rule, how your intended order compares with the broker contract. It turns the checks that normally fail only after you press Send into a report you can read before you send.

It does not trade. There is no OrderSend, no OrderCheck, no CTrade, no price suggestion, no automatic normalization and no account-risk calculation in version 1.00.

### What it reads

Point, tick size, volume minimum / maximum / step, stops level, freeze level, bid, ask, spread, trade mode and the symbol order permissions. Point measures broker distance; tick size is the allowed price increment. The two are shown separately, because a price can be a valid number of digits and still be off the tick grid.

### What it checks

* Entry direction: BUY\_STOP must be above Ask, SELL\_STOP must be below Bid.
* Price tick grid for entry, Stop Loss and Take Profit.
* Volume minimum, maximum and step.
* Stops-level distance for entry, Stop Loss and Take Profit.
* Whether the symbol permits stop orders, Stop Loss and Take Profit.
* Quote age. A stale or missing quote can never produce a pass.

For an off-grid price or volume it also shows the adjacent grid values and the grid quantum. For volume, only neighbours inside the reported volume limits are shown. These are neutral grid facts: the indicator never changes your input, never fills a field for you and never presents a value as a recommended order size.

![Panel reporting INVALID: volume below the symbol minimum, volume off the step grid, entry on the wrong side of Ask](https://c.mql5.com/18/183/01-invalid__1.png)

*A failing input set: the volume is below the symbol minimum and off the step grid, and the entry sits on the wrong side of Ask. Each row names the rule and the value.*

### Result states

* **CHECKS PASS** - the completed static checks found no failed rule. This is not a server acceptance guarantee.
* **INVALID** - at least one rule failed. The row names the rule, the entered value and the required distance or grid.
* **CHECK** - an input or a contract value needed for a complete check was unavailable.
* **UNKNOWN** - a single rule could not be completed. The indicator does not invent a replacement value.
* **INFO** - context that is not a failure, for example an optional Stop Loss that was not set.

![Panel reporting CHECKS PASS for a valid entry and volume](https://c.mql5.com/18/183/02-checks-pass__1.png)

*The same symbol with a valid volume and an entry above Ask on the tick grid. The footer still states that this is a static pre-check.*

### Install and first run

1. Download PendingOrderInspector.mq5. This CodeBase release is a single standalone source file, so no include files have to be placed anywhere.
2. Compile it in MetaEditor and attach the indicator to the symbol you want to inspect.
3. In Inputs choose BUY\_STOP or SELL\_STOP, then enter your intended entry price and volume. Add Stop Loss and Take Profit if your plan uses them.
4. Read the overall state and every non-pass row before you place the order manually.

An entry price of 0.0 is deliberately not replaced with a market price; the panel reports *CHECK: Set an entry price in Inputs* instead.

### Inputs

* **InpOrderType** - BUY\_STOP or SELL\_STOP.
* **InpEntryPrice, InpStopLoss, InpTakeProfit, InpVolume** - the values you intend to send. They are inspected, never adjusted.
* **InpRequireStopLoss, InpRequireTakeProfit** - treat an unset optional level as a required field.
* **InpMaxQuoteAgeSeconds** - maximum quote age for a complete check, default 60.
* **InpPanelX = 16, InpPanelY = 24** - panel offsets from the fixed upper-left corner.
* **InpShowLines** - show non-draggable reference lines for entry, SL and TP.

### Scope of version 1.00

One chart symbol and the two pending stop types. Limit orders, stop-limit orders, draggable inputs, multi-symbol monitoring, alerts, CSV export, position management and risk sizing are outside this version.

![What the indicator reads and what it never does](https://c.mql5.com/18/183/03-scope__1.png)

Use it on a demo account first. This is a static pre-check: quotes and server conditions can change after the panel refreshes, and the broker or server may still reject a request the panel found clean.
