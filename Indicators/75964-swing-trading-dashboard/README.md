# Swing Trading Dashboard

- **Catégorie** : Indicators
- **Auteur** : [Marian Beceanu](https://www.mql5.com/en/users/zorbacc)
- **Publié** : 2026-08-10T18:40Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/75964
- **Fichiers** : `Swing_Trading_Dashboard.mq5`

> Swing Trading Dashboard is a visual indicator for MetaTrader 5 (it does not generate automatic trade signals it only displays information on the chart). Essentially it's a "dashboard" panel that calculates the recent swing trading range and shows where the current price sits relative to it mid-range, near a boundary, or already broken out.

## Description

[![SWING 1](https://c.mql5.com/18/182/Screenshot_20260810_203547__1.png "SWING 1")](https://c.mql5.com/18/182/Screenshot_20260810_203547.png "https://c.mql5.com/18/182/Screenshot_20260810_203547.png")

[![SWING 2](https://c.mql5.com/18/182/Screenshot_20260810_203627__1.png "SWING 2")](https://c.mql5.com/18/182/Screenshot_20260810_203627.png "https://c.mql5.com/18/182/Screenshot_20260810_203627.png")

**How the logic works:**

1. Takes the last InpLookbackBars closed candles (excludes the current, unfinished bar).
2. Finds the highest High ( RANGE HIGH ) and lowest Low ( RANGE LOW ) within that lookback.
3. Calculates a "buffer zone" ( InpZonePercent ) near each boundary — a resistance zone near the high and a support zone near the low.
4. Compares the current closing price against these levels and displays a status:
   * **BULLISH BREAKOUT** – price has broken above the range high
   * **BEARISH BREAKDOWN** – price has broken below the range low
   * **TESTING RESISTANCE ZONE** – price is in the upper zone, near the high
   * **TESTING SUPPORT ZONE** – price is in the lower zone, near the low
   * **MID-RANGE OSCILLATION** – price is somewhere in the middle, no clear signal

The panel refreshes every InpTimerSeconds seconds (via OnTimer ), not on every tick.

### How it can be used in real trading

It's essentially a **context tool**, not a standalone entry signal. You can use it to:

* **Quickly identify the current range** without manually drawing support/resistance lines.
* **Filter entries** — avoid buying/selling in the middle of the range (where whipsaw risk is high) and wait for price to reach a marked zone.
* **Confirm breakouts** — when the status switches to BULLISH BREAKOUT / BEARISH BREAKDOWN, you can combine this with volume or another confirmation indicator before entering a trade.
* **Monitor multiple symbols at once** — since it's lightweight, you can run it on several charts to quickly scan which markets are near a range break.

It doesn't account for overall trend, volume, or volatility (ATR) — so it's best combined with other indicators or with contextual analysis (news, trading session, etc.).

### Explanation of each input

**Swing Settings:**

* InpLookbackBars (default 20) — how many historical bars are used to calculate range high/low. Smaller = more reactive range but noisier. Larger = more stable range but slower to react.
* InpZonePercent (default 15%) — how "thick" the resistance/support layer is near the range edges, as a percentage of the range's span. Larger = wider zones, so the "testing" status triggers earlier.
* InpTimerSeconds (default 1) — how often (in seconds) the panel recalculates and redraws.

**UI Position & Scaling:**

* InpShowPanel — shows/hides the entire panel.
* InpPanelX , InpPanelY — panel offset from the chart's top-left corner, in pixels.
* InpBaseFontSize (default 10) — base font size; all other dimensions (title, text, panel width/height) auto-scale from this number.

**Colors:**

* InpColorBackground — background color theme for the panel (dropdown with 5 preset options).
* InpColorTitle — color of the title and footer text.
* InpColorText — color of standard text (symbol, range high/low).
* InpColorNeutral — color used for status/action when it's neither breakout, breakdown, nor testing a zone (default yellow).
* InpColorBorder — color of the panel's border.

(The breakout/breakdown/testing signal colors — green, red, orange — are hardcoded in the code, not configurable inputs.)

### A few trading methods using this indicator

1. **Breakout + retest** — wait for a BULLISH BREAKOUT / BEARISH BREAKDOWN status, then wait for price to pull back and retest the old range boundary (now acting as support/resistance) before entering, to avoid false breakouts.
2. **Range fading (mean reversion)** — when the status is TESTING RESISTANCE ZONE, look for sell signals (rejection, reversal pattern), assuming the range holds; symmetrically for TESTING SUPPORT ZONE with buy signals. Works best in non-trending markets.
3. **Multi-timeframe trend confirmation** — put the indicator on H4 or D1 for overall context (where the larger range sits), then take entries on M15/H1 only in the direction of the higher-timeframe status.
4. **"Do not trade" filter** — if the status is MID-RANGE OSCILLATION, simply stay out; only enter once price reaches one of the marked zones.

Keep in mind the indicator doesn't manage risk, stop-loss, or position size — any of the methods above should be combined with your own risk management.
