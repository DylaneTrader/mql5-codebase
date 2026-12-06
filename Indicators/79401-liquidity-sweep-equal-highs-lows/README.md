# Liquidity Sweep Equal Highs Lows

- **Catégorie** : Indicators
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-11-10T12:11Z
- **Mis à jour** : 2026-11-20T15:20Z
- **Source** : https://www.mql5.com/en/code/79401
- **Fichiers** : `Liquidity_Sweep_Equal_Highs_Lows_v1_00.mq5`

> Liquidity indicator for MT5 on Gold (XAUUSD), forex and indices: equal highs and equal lows from swings, marked as swept when a wick runs the level and the candle closes back. Open source code.

## Description

Equal highs and equal lows on Gold (XAUUSD) or any symbol are drawn as liquidity lines: two or more confirmed swings that end within a small distance, measured as a fraction of ATR, with no candle between them running the level first. Every new swing at the same price adds a touch to the line.

When a later candle trades beyond the line and closes back inside, the level is marked as swept, the buy side or sell side liquidity was taken and price returned. When the candle closes beyond the line, the level is marked as taken instead, so a real breakout is not confused with a sweep.

Swings are confirmed on closed bars, so the lines appear a few bars after the second swing and do not repaint. A sweep shows where stops were run, it does not say where price goes next. Test it on your symbols before you trade it.

![Liquidity Sweep Equal Highs Lows indicator marking equal lows and a buy side liquidity sweep on a XAUUSD M15 chart in MetaTrader 5](https://c.mql5.com/18/561/xpro_liquidity_sweep_equal_highs_lows.png)

### Settings

* **Swing length**: bars on each side that confirm a swing. Default 3.
* **Tolerance**: two swings count as equal when they differ less than this many ATR. Default 0.10.
* **ATR period**: default 14.
* **Maximum bars between the two swings**: default 100.
* **Bars to scan**: history used on load. Default 1500.
* **Show equal highs / equal lows**, **maximum active levels**, **maximum swept levels**, **keep taken levels**, colours, line width and font size.
* **Alerts**: new equal high or low and sweep, by popup, push and sound.
* **Object prefix**: change it to run two copies on one chart.

### What it needs

Any symbol, any timeframe, any broker. It only draws lines and labels, it never trades.

### Make it yours

Try it on XAUUSD, EURUSD, GBPUSD, US30 and NAS100 on M5, M15 and H1. A tighter tolerance keeps only clean double tops and bottoms, a wider one finds more pools. Liquidity sweeps are the first step of many Smart Money Concepts setups: the sweep, then a change of character, then a return to an order block or a fair value gap. XP\_AddSwing builds the levels and XP\_CheckSweeps classifies sweep or taken, both ready to reuse as a filter in your own EA.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it.

Provided as is, use at your own risk.

### Changelog

* v1.0 - 2026-11-02 - Initial release
