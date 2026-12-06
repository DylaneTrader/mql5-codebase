# Symmetrical Triangle Detector - objective, non-repainting triangle rules with Gann box

- **Catégorie** : Indicators
- **Auteur** : [Augusto Martin D'anna](https://www.mql5.com/en/users/augustodanna)
- **Publié** : 2026-11-17T15:28Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79710
- **Fichiers** : `SymmetricTriangle.mq5`

> Detects horizontal symmetrical triangles with objective, non-repainting rules (pivot zigzag, 3+2 touches, symmetry, no wicks or bodies breaking the lines) and draws them to the apex with breakout arrows and an optional Gann box.

## Description

![](https://c.mql5.com/18/561/cb_tri.png)Most traders draw triangles by eye. This indicator detects horizontal symmetrical triangles with fixed, measurable rules, so the same chart always gives the same triangles. It works on closed bars only and does not repaint. It is a port of my open-source TradingView script with the same detection rules.

### Detection rules

* Pivots with N bars on each side, joined in an alternating zigzag (two highs in a row keep the higher, two lows keep the lower).
* The last 4 to 8 pivots: upper line through the first and last high, lower line through the first and last low; the other pivots must stay inside.
* At least 3 touches on one line and 2 on the other (touch = pivot within the tolerance of its line).
* Symmetric: the upper line falls, the lower line rises, the steeper slope is at most RatioMax times the flatter one.
* Horizontal: the middle axis moves less than AxisPct % of the initial height; compact: limited slope and height in ATR.
* Clean: no wick or body breaks the lines between the first and the last touch, and at least FillPct % of the candles reach a line.
* The apex is ahead of the last touch and no farther than ApexK times the pattern width.

The pattern ends at the first wick out of the lines (or a close outside from the 0.75 time mark on), marked with an arrow, or at the apex. The optional Gann box goes from the first touch to the apex (price 0 / 0.5 / 1, time 0.75 and 0.9).

### Implementation notes

* Bars are processed once each, in chronological order, so the history and live bars follow exactly the same logic.
* All thresholds are multiples of Wilder ATR(14), so the inputs work on any market and timeframe.
* Everything is drawn with chart objects (prefix STRI\_), removed when the indicator is removed.

This is a pattern detection tool, not a trading signal: in my tests, trading these breakouts had no edge after costs.
