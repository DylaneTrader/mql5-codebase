# Relative Volume (RVOL) Indicator in a Subwindow

- **Catégorie** : Indicators
- **Auteur** : [Theophilus Adebomi Adeniyi](https://www.mql5.com/en/users/adeniyisaliucharles)
- **Publié** : 2026-11-17T16:16Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79713
- **Fichiers** : `RVOL.mq5`

> Relative Volume (RVOL) in a subwindow: the volume of every bar divided by its normal volume, drawn as a color-coded histogram with reference levels and a live text label.

## Description

### Relative Volume (RVOL) Indicator in a Subwindow

### The idea behind it

Raw volume bars are hard to judge: is 1,800 ticks a lot or a little? It depends on the symbol, the timeframe and the time of day. Relative Volume answers that question by comparing a bar with what is normal for it:

**RVOL = volume of the bar / average volume**

A value of 1.0 means "as usual", 2.0 means twice the usual volume, 0.5 means half of it. Unusually high RVOL shows that the market is paying attention: news, breakouts, stop runs and the start or end of a trend usually come with it. A breakout on low RVOL is more likely to fail than the same breakout on high RVOL.

The "usual" volume can be measured in two ways:

* **Previous N bars**: the average of the N bars before the current one. Works on every timeframe.
* **Same time of day, previous N days**: the average volume of the bars that opened at the same time on the previous N trading days. Intraday volume has a strong daily rhythm (quiet Asian hours, busy London and New York opens), and this mode removes it, so the opening hour is not always flagged as "high".

The calculation is incremental: after the first pass only the last bar and new bars are recalculated on each tick.

### How to interpret it

* **Histogram**: one bar per candle, showing RVOL of that candle. The subwindow scale starts at 0.
* **Three colors**: the normal color for RVOL below the high level, the second color for RVOL at or above the high level (elevated activity), the third color for RVOL at or above the extreme level (exceptional activity).
* **Dotted horizontal levels**: 1.0 (average volume), the high level and the extreme level.
* **Text label** in the upper left corner of the subwindow: RVOL of the last closed bar with its status (normal, HIGH or EXTREME), and RVOL of the live bar.
* The volume of the live (still forming) bar is incomplete, so its RVOL starts near 0 and grows during the bar. Judge a signal by the closed bar; the live value shows how the current bar is developing.
* Bars for which there is not enough history for the average are left empty: the first N bars in the "Previous N bars" mode, and bars with fewer than 3 days (or fewer than N days if N is smaller than 3) of data in the same-time mode.
* Typical readings: a high RVOL bar with a large range suggests real participation behind the move; a high RVOL bar with a small range suggests absorption; a breakout with RVOL near or below 1.0 is a weak one.

![](https://c.mql5.com/18/561/RVOL_Fig1.png)

*Fig. 1. RVOL(Bars,20) in the subwindow of an EURUSD H1 chart: histogram with the 1.0, high and extreme levels and the text label. The image is black & white according to the Code Base image guidelines; the three histogram colors are configurable.*

### External variables (inputs)

| Input | Default | Purpose |
| --- | --- | --- |
| **Baseline** | | |
| InpMode | RVOL\_MODE\_BARS | How the average volume is measured: previous N bars (RVOL\_MODE\_BARS) or same time of day on the previous N days (RVOL\_MODE\_SAME\_TIME). The same-time mode needs an intraday timeframe; on D1 and above the indicator uses the previous N bars instead and prints a message in the Experts tab. |
| InpPeriod | 20 | N: number of bars (bars mode) or number of days (same-time mode) in the average. Must be at least 1. |
| InpVolumeType | RVOL\_VOL\_TICK | Volume used in the calculation: tick volume or real volume. If a bar has no real volume, its tick volume is used. |
| **Levels** | | |
| InpHighLevel | 1.5 | RVOL level from which volume is considered elevated (second histogram color, dotted level line). Must be greater than 0. |
| InpExtremeLevel | 3.0 | RVOL level from which volume is considered extreme (third histogram color, dotted level line). Must not be lower than the high level. |
| **Colors and label** | | |
| InpColorNormal | clrGray | Histogram color for RVOL below the high level. |
| InpColorHigh | clrDodgerBlue | Histogram color for RVOL at or above the high level. |
| InpColorExtreme | clrOrangeRed | Histogram color for RVOL at or above the extreme level. |
| InpShowLabel | true | Shows the text label with the RVOL of the last closed bar and of the live bar in the subwindow. |
| InpLabelColor | clrGray | Color of the text label. |

### Recommended use

* **Intraday charts (M1 to H4).** Prefer RVOL\_MODE\_SAME\_TIME : it compares a bar with the same hour of the previous days, so the normal daily volume pattern does not distort the picture. Bars at the start of the history and bars right after a long gap have fewer comparison days and may be empty or less reliable.
* **Daily and higher charts.** Use RVOL\_MODE\_BARS . N = 20 is roughly one trading month on D1.
* **Choosing N.** A small N reacts quickly to changes in activity but is noisy; a large N gives a stable baseline but reacts slowly after a regime change.
* **Volume source.** On Forex and CFD symbols the terminal provides tick volume only, which is a proxy for activity and not for traded lots, and it can differ between brokers. On exchange symbols with real volume, set InpVolumeType to RVOL\_VOL\_REAL .
* **Levels.** The default 1.5 and 3.0 are only starting points. Look at the history of your symbol and set the levels so that the extreme color marks only a few percent of the bars.
* **Several instances.** You can attach the indicator more than once with different settings; each copy creates its own label, named after its mode and N.
* **Chart objects.** The indicator creates one text label (when InpShowLabel is enabled) and deletes it when the indicator is removed or reloaded.
* **Account types.** It is a visual indicator: it does not trade, does not need DLLs and works the same on netting and hedging accounts.
* RVOL is a context filter, not a signal by itself. Use it together with price action, levels or your own entry rules.
