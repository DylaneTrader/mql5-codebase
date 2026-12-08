# Bitcoin Falling Knife Grid EA

- **Catégorie** : Experts
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-12-08T08:56Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80733
- **Fichiers** : `Bitcoin_Falling_Knife_Grid_EA_v1_00.mq5`

> Bitcoin (BTCUSD) grid EA for crashes on MT5. Buys in rungs spaced by ATR after a drop from the recent high, same lot on every rung, closes the basket at the average price plus 1 ATR or at a loss limit in percent of the balance. Open source code.

## Description

When Bitcoin (BTCUSD) drops a third of its price in a few days, as it did in early December 2026, putting the whole position in at one price is how a trader catches the falling knife. This EA splits the buy into rungs. The first buy comes when price is 3 ATR below the highest high of the last 24 bars, and every next buy comes 1.5 ATR below the last one, always with the same lot.

All rungs are one basket. It closes everything when the bid reaches the average price of the basket plus 1 ATR. It stops adding at 5 rungs, and it closes the basket when the floating loss reaches 10% of the balance.

This is a grid with no stop on each trade. If Bitcoin keeps falling after the last rung, the loss grows until the loss limit closes the basket. Test it on a demo account with your broker first.

![Bitcoin Falling Knife Grid EA on a BTCUSD H1 chart in MetaTrader 5: buy rungs spaced by ATR during a crash, average price and basket target](https://c.mql5.com/18/564/xpro_bitcoin_falling_knife_grid_ea.png)

### Settings

* **ATR period**: 14, on the chart timeframe, read on the last closed bar.
* **Bars used to find the recent high**: 24. **First buy**: when the ask is 3.0 ATR below that high.
* **Next rung**: 1.5 ATR below the last buy. **Maximum rungs**: 5. One new rung per bar at most.
* **Lot of every rung**: 0.01, the same on every rung, no multiplier. It is rounded to the volume step of your symbol.
* **Close the basket**: at the average price + 1.0 ATR.
* **Loss limit**: 10% of the balance on the floating loss of the basket, 0 turns it off. **Spread filter**: skip new buys above this many points, 0 = off.
* **Magic number** and order comment.

### What it needs

Any symbol that allows buys, made for BTCUSD and other crypto CFDs on H1. It works on hedging accounts (one position per rung) and on netting accounts (one merged position). It checks free margin before every buy, rounds the lot to your broker volume step and keeps one plain status line in the chart corner. It only buys, it never sells short.

### Make it yours

Backtest it on BTCUSD and ETHUSD, then on XAUUSD, XAGUSD, US30 or NAS100, on M15, H1 and H4, and compare how many baskets reach the target and how many hit the loss limit. Add a trend filter, a Smart Money Concepts liquidity sweep or a support and resistance zone before the first buy, or a session and news filter. XP\_Basket, XP\_Buy and XP\_CloseAll are short functions you can copy into your own grid.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. Questions, suggestions and your own tests are welcome in the comments below. Provided as is, use at your own risk.

Related: [XANDER Grid XAUUSD](https://www.mql5.com/en/code/71776 "https://www.mql5.com/en/code/71776"), [Basket Pair Closer](https://www.mql5.com/en/code/78799 "https://www.mql5.com/en/code/78799"), [Daily Loss and Profit Lock](https://www.mql5.com/en/code/79825 "https://www.mql5.com/en/code/79825"), [Risk Lot Size Calculator Panel](https://www.mql5.com/en/code/79402 "https://www.mql5.com/en/code/79402").

### Changelog

v1.0 (2026-12-08): initial release.
