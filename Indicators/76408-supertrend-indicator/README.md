# SuperTrend Indicator

- **Catégorie** : Indicators
- **Auteur** : [Syed Jawad Hussain Naqvi](https://www.mql5.com/en/users/alikazim098765)
- **Publié** : 2026-08-21T07:22Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76408
- **Fichiers** : `Super_Trend_Indicator.mq5`

> A custom SuperTrend indicator built from first principles, combining an ATR-based volatility band with a ratchet mechanism to produce a clean, non-repainting trend line. Internal recursive state is managed through properly registered calculation buffers, avoiding the state-loss bugs common in manually-managed array implementations. From the article series "Making Custom Indicators for Beginners."

## Description

**SuperTrend Indicator — Detailed Description**

A complete SuperTrend indicator implementation for MetaTrader 5, built from first principles rather than adapted from an existing template. The indicator combines three core ideas: a volatility-scaled envelope derived from ATR (Average True Range), a ratchet mechanism that only ever tightens the band in the trend's favor rather than jumping around with every new bar, and a binary trend flag that flips only when price genuinely closes through the band on the opposite side.

What sets this implementation apart is how its internal recursive state is handled. Rather than storing the band's memory in plain, manually-managed arrays — a common source of subtle bugs where state can silently reset or lose continuity across bars — the internal upper-band, lower-band, and trend-flag values are registered as proper indicator calculation buffers (INDICATOR\_CALCULATIONS). This hands their sizing and bar-to-bar persistence over to the terminal itself, eliminating an entire category of bug that can otherwise cause a SuperTrend line to behave erratically, particularly during backtesting.

The indicator uses consistent series indexing throughout, with a deliberate seeding process on first load that establishes the recursive state from the oldest usable bar in the available history, rather than assuming zero or default values. Buy and sell arrows are only plotted after a trend reversal is confirmed on a bar that is no longer at risk of being reprocessed — a small but important detail that prevents an arrow from appearing and then vanishing on the next tick, which is a common visual bug in less careful implementations.

[![](https://c.mql5.com/18/183/F1__2.png)](https://c.mql5.com/18/183/F1__1.png "https://c.mql5.com/18/183/F1__1.png")

This indicator was built, reviewed, and refined through multiple rounds of technical review as part of the "Making Custom Indicators for Beginners" article series, where every design decision — including a real, documented bug in an earlier version and its fix — is explained in full. It is provided here as a clean, standalone, non-repainting SuperTrend implementation suitable for direct use or as a reference for anyone building their own custom trend indicators in MQL5.
