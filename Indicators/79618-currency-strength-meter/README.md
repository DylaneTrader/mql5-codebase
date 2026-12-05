# Currency Strength Meter

- **Catégorie** : Indicators
- **Auteur** : [Winston Teddy Meyn](https://www.mql5.com/en/users/teddymeyn)
- **Publié** : 2026-11-23T05:06Z
- **Mis à jour** : 2026-11-23T15:10Z
- **Source** : https://www.mql5.com/en/code/79618
- **Fichiers** : `Currency_Strength_Meter.mq5`

> Shows the relative strength of USD, EUR, GBP, JPY, CHF, CAD, AUD and NZD, plus an optional gold (XAU) line, built from the 28 major pairs, with a strongest-to-weakest ranking panel.

## Description

Currency Strength Meter breaks the forex market down into its 8 major currencies and shows which ones are gaining and which are losing against the rest, in a separate window under the chart. An optional ninth line shows gold (XAU) against the same currency basket.

How it works

• For every bar, the indicator measures the change of each of the 28 major pairs over the lookback (default 20 bars) on the chart timeframe.

• Each pair counts for both of its currencies: a rising pair adds to the base currency and subtracts from the quote currency.

• A currency's strength is the average of its contributions from the pairs that contain it, so the lines are centred around the zero level.

• Two methods: percent change, or change in ATR units (the change divided by the pair's average true range over the same bars), which puts quiet and volatile pairs on a similar scale.

• Gold (XAU) = the XAUUSD change plus the USD strength, i.e. gold measured against the whole basket rather than against the dollar alone.

• Optional smoothing (simple moving average of the strength values).

Lines

• One line per currency, each with its own colour, plus a zero level.

• The two currencies of the chart symbol are drawn with thicker lines (for example EUR and USD on EURUSD, XAU and USD on XAUUSD).

Panel

• Currencies ranked from strongest to weakest with the current value.

• An arrow showing whether each currency is rising or falling compared with the previous bar.

• The chart symbol's currencies are marked with \*.

• The strongest vs weakest currency and the pair that combines them. This is information only, not a trade signal.

Notes

• Works with brokers that add a prefix or suffix to symbol names (for example EURUSD.pro or EURUSDm): enter them in the inputs.

• If a pair does not exist at your broker, it is skipped and listed in the panel. The remaining pairs are still used.

• While the history of the other symbols is still downloading, the panel shows Loading history ... and the indicator recalculates by itself when the data arrives. A pair whose history still has not arrived after about a minute is skipped and listed in the panel.

• The first open on a new timeframe can take a few seconds while MetaTrader loads the history of all 29 symbols.

• Works on any chart symbol and timeframe. Values are calculated on the chart timeframe.

The indicator only reads prices and draws on the chart. It never opens, modifies or closes trades and makes no promise about results.

Inputs

Input — Default — Meaning

Symbol prefix — (empty) — Text your broker adds before symbol names

Symbol suffix — (empty) — Text your broker adds after symbol names

Show gold (XAU) line from XAUUSD — true — Gold line on/off

Gold symbol name — XAUUSD — Gold symbol without prefix or suffix

Method — Percent change — Percent change or change in ATR units

Lookback (bars) — 20 — Bars over which each pair's change is measured

Smoothing period — 3 — Moving average of the strength values, 1 = off

Bars to calculate — 500 — Number of recent bars to calculate

Currency colours — lime / blue / red / white / pink / orange / orchid / aqua / gold — USD, EUR, GBP, JPY, CHF, CAD, AUD, NZD, XAU

Thicker lines for the chart symbol's currencies — true — Highlight on/off

Normal / highlighted line width — 1 / 3 — Line widths

Show ranking panel — true — Panel on/off

Panel on main chart — true — false = panel inside the indicator window

Panel X / Y offset, font size — 10 / 20 / 8 — Panel layout

Panel background / text colour — dark / grey — Panel colours

![Currency Strength Meter on EURUSD H1](https://c.mql5.com/18/561/CSM_EURUSD_H1.png "Currency Strength Meter on EURUSD H1")
