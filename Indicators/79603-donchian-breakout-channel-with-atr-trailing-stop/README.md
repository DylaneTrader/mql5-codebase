# Donchian Breakout Channel with ATR Trailing Stop

- **Catégorie** : Indicators
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-11-16T01:53Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79603
- **Fichiers** : `FXEA_Donchian_Trail.mq5`

> Plots a Donchian channel built from closed bars, arrows after a close outside the channel and a two-colour ATR trailing stop line that follows the breakout direction.

## Description

The indicator combines a Donchian channel with an ATR trailing stop line. The channel on each bar is the highest high and the lowest low of N\_Channel bars that end two bars back, so the bar that is tested for a breakout is not part of its own channel. A breakout is registered when the previous bar closes above the upper line or below the lower line, and an arrow is placed on the bar that follows it.

After a breakout the trailing stop line starts at the close minus or plus Trail\_ATR times the ATR. While no new breakout occurs, the line only moves in the breakout direction. When a close crosses the line, it disappears until the next breakout. The line is green after an upward breakout and red after a downward breakout. On every bar that follows a close outside the channel, the line is set again from the close of that bar.

The channel and the breakout test use closed bars only. The trailing stop value on the bar that is still forming follows its current close and becomes final when the bar closes. Arrows are placed 0.4 ATR below the low or above the high of the bar. The same arrow symbol is used for both directions, so the direction is read from its position relative to the bar.

**Input parameters**

* **N\_Channel** - Donchian channel length in bars (default 40).
* **Trail\_ATR** - distance of the trailing stop line as a multiple of the ATR (default 8.0).
* **ATR\_Period** - ATR period (default 14).
* **ShowArrows** - show the breakout arrows (default true).

Buffers: 0 - upper channel, 1 - lower channel, 2 - trailing stop, 3 - trailing stop colour index (0 up, 1 down), 4 - breakout arrows. The empty value of the plots is 0. The indicator does not place or manage trades.

![](https://c.mql5.com/18/561/donchian_trail.png)

Donchian channel, breakout arrows and ATR trailing stop on EURUSD H1
