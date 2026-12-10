# Narrow Range Bars - NR7 and inside-bar compression marks

- **Catégorie** : Indicators
- **Auteur** : [INFOTECH ACADEMY (PVT) LTD](https://www.mql5.com/en/users/pavi1990)
- **Publié** : 2026-12-10T17:24Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80835
- **Fichiers** : `NarrowRangeBars.mq5`

> Marks bars whose range is the narrowest of the last N bars (NR4, NR7 and so on) with a dot under the bar. Narrow range inside bars get their own colour. Closed bars only, with optional alerts.

## Description

**Narrow Range Bars** marks the bars on which the market went quiet. A bar is marked when its range (high minus low) is the narrowest of the last N bars, the pattern known as NR4, NR7 and so on from the work of Toby Crabel. Such bars show a contraction of volatility, and a contraction is often followed by an expansion: a strong move away from the narrow bar.

The indicator draws a small dot under every such bar directly on the price chart. If the narrow range bar is also an inside bar - its high and low are both within the previous bar - the dot has a different colour, because this combination is a tighter compression than a narrow range bar alone.

![Narrow Range Bars on BTCUSD M15](https://c.mql5.com/18/564/NarrowRangeBars_BTCUSD_M15.png "Narrow Range Bars on BTCUSD M15")

### What is displayed

* **Blue dot** - the bar has the narrowest range of the last N bars.
* **Orange-red dot** - the bar has the narrowest range of the last N bars and is an inside bar.

### Input parameters

* **Number of bars to compare** - N, default 7 (NR7); use 4 for NR4. Minimum 2.
* **Mark narrow range bars that are not inside bars** - set to false to show only the orange-red dots, default true.
* **Distance of the mark below the bar (pixels)** - vertical offset of the dot, default 10.
* **Popup alert on a new mark** - shows an alert window when a marked bar closes, default false.
* **Push notification on a new mark** - sends a notification to the mobile terminal, default false.

### How to use

A marked bar is a setup, not a signal. The common way to trade it is to watch the high and the low of the marked bar and to act when a later bar breaks one of them, in the direction of the break. The marks are most useful on the daily and H4 timeframes and inside an existing trend, where a pause is more likely to resolve in the direction of the trend. The alert text contains the high and the low of the marked bar.

### Notes

Only closed bars are marked, so a dot never appears and then disappears: the bar that is still forming is always left without a mark. A bar is marked only when its range is strictly smaller than the range of each of the previous N-1 bars. Alerts are generated once per bar and never while history is loading.

The indicator works on any symbol and timeframe and uses no DLLs, chart objects or external data. Buffer 0 holds the low of plain narrow range bars and buffer 1 the low of narrow range inside bars; all other bars contain EMPTY\_VALUE, so the marks can be read from an Expert Advisor with iCustom and CopyBuffer. The indicator is not a trading system.
