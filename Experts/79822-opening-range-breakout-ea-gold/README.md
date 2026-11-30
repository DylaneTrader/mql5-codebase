# Opening Range Breakout EA Gold

- **Catégorie** : Experts
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-11-20T10:11Z
- **Mis à jour** : 2026-11-30T00:23Z
- **Source** : https://www.mql5.com/en/code/79822
- **Fichiers** : `Opening_Range_Breakout_EA_Gold.mq5`

> Opening range breakout EA for MT5 on Gold (XAUUSD), forex and indices: trades the first candle that closes outside the opening range, stop at the range, target in multiples of the stop, lot by risk, end of day close. Open source code.

## Description

The first 30 minutes after the open on Gold (XAUUSD) set a high and a low, and this EA trades the first candle that closes outside them. It reads the range once the window is over, from 10:00 server time by default, and then waits up to 180 minutes for a close above the high or below the low. A wick through the level is not enough, the candle has to close beyond it.

One market position per day by default. The stop goes on the other side of the range, or in the middle if you prefer, the target is 1.5 times the stop distance and the lot is sized to risk 1 percent of the balance. Whatever is still open at 22:00 server time is closed, so nothing stays overnight.

Ranges that are too tight or too wide can be skipped with a minimum and maximum height in points. A breakout can fail and come back into the range, so test the session time and the target on your broker before going live.

![Opening Range Breakout EA Gold with the 30 minute range box, the buy on the breakout close, the stop at the range low and the target on a XAUUSD M5 chart in MetaTrader 5](https://c.mql5.com/18/562/xpro_opening_range_breakout_ea_gold.png)

### Settings

* **Range start** (10:00, server time, HH:MM), **Range length** (30 minutes) and **Minutes after the range** in which a breakout is taken (180).
* **Breakout buffer**: extra distance beyond the range, in points. Default 0.
* **Allowed direction**: buy and sell, buy only or sell only. **Maximum trades per day**: 1.
* **Lot mode**: fixed lot or risk percent of balance or equity. Defaults: risk 1 percent, fixed lot 0.01.
* **Stop loss placement**: other side of the range (default) or middle of the range. **Take profit**: 1.5 times the stop distance, 0 turns it off.
* **Close at the end time** (on) and **End time** (22:00 server time).
* **Minimum** and **maximum range height** in points (0 = no limit) and **maximum spread** to open (0 = no limit).
* **Trade on Monday** and **Trade on Friday**: both on.
* **Magic number**, **order comment**, **slippage** and **show status** with the range box on the chart.

### What it needs

Any symbol. Use a timeframe equal to or lower than the range length, M1 to M30 for a 30 minute range. On a higher timeframe it writes a message in the log and does not trade. Times are broker server time, so set them for your broker: 10:00 is the London open on a GMT+2 server and 16:30 the New York stock open. Decisions are made on closed candles only. It manages only positions with its own magic number on the chart symbol and checks the free margin before every order. Netting and hedging accounts both work, since it holds one position at a time.

### Make it yours

Run your own backtests on XAUUSD, XAGUSD, EURUSD, GBPUSD, US30 or NAS100 and compare a 15, 30 and 60 minute range, M5 against M15, and a target of 1.0, 1.5 and 2.0. XP\_OnNewBar holds the whole decision, so it is the place to add a trend filter, a news pause, Smart Money Concepts structure or a second session. XP\_Lot, XP\_MarginOk and XP\_CloseAll are ready to copy into your own EA. If you only want the range drawn, the free Opening Range Breakout Box indicator does that.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. Questions, suggestions and your own tests are welcome in the comments below.

Related: [Opening Range Breakout Box](https://www.mql5.com/en/code/79471 "https://www.mql5.com/en/code/79471"), [Supertrend EA Gold Breakeven](https://www.mql5.com/en/code/79531 "https://www.mql5.com/en/code/79531"), [Daily Loss and Profit Lock](https://www.mql5.com/en/code/79825 "https://www.mql5.com/en/code/79825"), [Risk Lot Size Calculator Panel](https://www.mql5.com/en/code/79402 "https://www.mql5.com/en/code/79402").

### Changelog

v1.0 (2026-11-20): initial release.
