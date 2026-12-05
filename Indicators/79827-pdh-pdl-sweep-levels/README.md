# PDH PDL Sweep Levels

- **Catégorie** : Indicators
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-11-20T10:23Z
- **Mis à jour** : 2026-11-30T00:24Z
- **Source** : https://www.mql5.com/en/code/79827
- **Fichiers** : `PDH_PDL_Sweep_Levels.mq5`

> Previous day high and low indicator for MT5 on Gold (XAUUSD), forex and indices: PDH, PDL, previous week high and low, day and week open, and an arrow when a closed candle sweeps a level and closes back inside. Open source code.

## Description

The previous day high and low on Gold (XAUUSD) are where the stops sit, and price often runs them and snaps back. This indicator draws the previous day high and low (PDH, PDL), the previous week high and low (PWH, PWL), today's open and this week's open, and puts an arrow on the candle that sweeps one of those levels.

A sweep counts only on a closed candle: the wick goes beyond the level and the close comes back inside. A poke through the low that closes above it gets a green arrow, a poke through the high that closes below it gets a red one. The forming candle never gets an arrow, so nothing appears and then disappears.

A sweep is a sign that stops were taken, not an entry by itself. Price can sweep, come back and keep going, so pair it with your own structure or confirmation.

![PDH PDL Sweep Levels with the previous day high and low, the previous week high, the day open and two sweep arrows on a XAUUSD M15 chart in MetaTrader 5](https://c.mql5.com/18/562/xpro_pdh_pdl_sweep_levels.png)

### Settings

* **Previous day high and low**, **previous week high and low** and **today open and this week open**: each can be turned on or off. All on by default.
* **Bars the lines extend to the right**: default 10. Colours for day, week and opens, and **text labels** with the price.
* **Mark sweeps** of the day levels and of the week levels: both on.
* **Minimum poke beyond the level**, in points: default 0. Raise it to ignore wicks of one or two points.
* **Alerts**: popup, push and sound, all off by default. They fire once, on the candle that just closed.

### What it needs

Any symbol, any timeframe below D1. Day and week are the broker server day and week, read from the D1 and W1 history, so the levels match the daily candle of your broker. If that history is not loaded yet the indicator waits and fills in when it arrives. Lines and labels are standard chart objects, the arrows are two indicator buffers, and it never trades. Push notifications need your MetaQuotes ID in the terminal options.

### Make it yours

Run it on XAUUSD, XAGUSD, EURUSD, GBPUSD, US30 or NAS100 and compare how often the London or New York session sweeps the PDH or PDL on M5 and M15. From an EA you can read it with iCustom: buffers 0 to 3 are PDH, PDL, PWH and PWL for every bar, buffer 4 the sweep of a low and buffer 5 the sweep of a high. It is a natural trigger next to Smart Money Concepts structure: wait for the sweep, then for the change of character. XP\_Prev and the sweep check inside OnCalculate are short and easy to reuse.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. Questions, suggestions and your own tests are welcome in the comments below.

Related: [Liquidity Sweep Equal Highs Lows](https://www.mql5.com/en/code/79401 "https://www.mql5.com/en/code/79401"), [Opening Range Breakout Box](https://www.mql5.com/en/code/79471 "https://www.mql5.com/en/code/79471"), [Forex Session Boxes](https://www.mql5.com/en/code/79219 "https://www.mql5.com/en/code/79219"), [Premium Discount OTE Zones](https://www.mql5.com/en/code/79819 "https://www.mql5.com/en/code/79819").

### Changelog

v1.0 (2026-11-20): initial release.
