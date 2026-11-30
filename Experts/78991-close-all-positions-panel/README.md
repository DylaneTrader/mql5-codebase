# Close All Positions Panel

- **Catégorie** : Experts
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-10-30T14:56Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78991
- **Fichiers** : `Close_All_Positions_Panel.mq5`

> Close all positions panel for MT5: seven buttons to close all, buys, sells, winners, losers, the chart symbol or delete pending orders, on Gold (XAUUSD), forex or any symbol, for manual trades and any EA. Open source code.

## Description

Seven buttons on the chart to close positions on Gold (XAUUSD), EURUSD or any symbol in one click: close all, close buys, close sells, close winners, close losers, close only the chart symbol, and delete pending orders. It works on manual trades and on positions opened by any other EA.

A magic number filter decides what the panel touches. 0 means everything on the account, manual trades included, any other value limits it to that EA. A scope switch limits the panel to the chart symbol or opens it to all symbols, and a line under the buttons shows how many positions it would close and their floating result.

Before each close an optional confirmation box asks Yes or No, so a misclick does not wipe the account. The positions are closed one by one with market orders, so in a fast market each one fills at its own price. The panel never opens a trade.

![Close All Positions Panel expert advisor on a MetaTrader 5 chart with seven close buttons](https://c.mql5.com/18/560/xpro_close_all_positions_panel.png)

### Settings

**Close / Exit**

* **Delete pending orders with Close All** (true): the Close All button also removes the pending orders that pass the filters.
* **Ask for confirmation before closing** (true): a Yes or No box before every close button. Delete Pending works without it.

**Filters**

* **Positions the panel works on** (All symbols): or Chart symbol only. The Close symbol button always works on the chart symbol.
* **Magic number** (0): 0 means all positions, manual trades included. Any other number limits every button to that magic.

**Panel**

* **Panel corner**, **Horizontal offset** (12 px), **Vertical offset** (28 px).
* **Button width** (134 px), **Button height** (24 px), **Font size** (9).
* Colors for the text, the neutral, buy, sell and Close All buttons, and the info line.

**Expert settings**

* **Max slippage** (30 points).
* **Print every action to the Experts log** (true): each closed ticket with its symbol and result.
* **Object prefix** (XP\_CAP\_): only objects with this prefix are created and removed.

### What it needs

* MetaTrader 5 with Algo Trading enabled. Hedging and netting accounts.
* It is an expert advisor, so it takes the EA slot of the chart. If another EA runs on that chart, open a second chart of any symbol and attach the panel there. With All symbols it manages the whole account from that chart.
* Winners and losers are decided by profit plus swap. Commission is not included in that check.

### Make it yours

Keep it on a spare chart next to a grid or martingale EA on XAUUSD, EURUSD, GBPUSD, US30, NAS100 or BTCUSD, set its magic number in the filter, and you have an emergency exit for that basket alone without touching your manual trades. Pair it with my [Basket Pair Closer](https://www.mql5.com/en/code/78799 "https://www.mql5.com/en/code/78799"), which closes the best winner with the worst loser automatically, and use this panel when you want to decide by hand. If you build your own EA, the close loop is a short function that walks the positions from the end and can be copied as it is.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it.

New versions and new tools are announced first on my MQL5 channel: [https://www.mql5.com/en/channels/xander](https://www.mql5.com/en/channels/xander "https://www.mql5.com/en/channels/xander")

Questions, suggestions and your own backtests are welcome in the Xander Lab group: [https://www.mql5.com/en/messages/02eec85e4364dd01](https://www.mql5.com/en/messages/02eec85e4364dd01 "https://www.mql5.com/en/messages/02eec85e4364dd01")

More tools on my profile: [https://www.mql5.com/en/users/09151993a](https://www.mql5.com/en/users/09151993a "https://www.mql5.com/en/users/09151993a")

Provided as is, use at your own risk.

### Related

* [Basket Pair Closer](https://www.mql5.com/en/code/78799 "https://www.mql5.com/en/code/78799")
* [Partial Close Multi TP Manager](https://www.mql5.com/en/code/78821 "https://www.mql5.com/en/code/78821")
* [XPro Trade Panel](https://www.mql5.com/en/code/71728 "https://www.mql5.com/en/code/71728")
* [Supply Demand Zones](https://www.mql5.com/en/code/78918 "https://www.mql5.com/en/code/78918")
* [Smart Money Concepts BOS CHoCH](https://www.mql5.com/en/code/78847 "https://www.mql5.com/en/code/78847")

### Changelog

* v1.0 - 2026-10-25 - Initial release
