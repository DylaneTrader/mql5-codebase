# Trend Regime Inspector for MetaTrader 5

- **Catégorie** : Indicators
- **Auteur** : [Guad Bibar](https://www.mql5.com/en/users/jojobar)
- **Publié** : 2026-08-08T16:53Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/75868
- **Fichiers** : `TrendRegimeInspector.mq5`

> Open-source indicator combining moving-average direction, ADX and Kaufman's Efficiency Ratio into a transparent trend-condition score. Informational only; no trade execution.

## Description

## Trend Regime Inspector for MetaTrader 5

Open-source, non-trading indicator for examining whether market conditions are directional or choppy. It never opens, modifies, or closes positions.

### Additional chart examples

[![XAUUSD Daily trend-condition example](https://c.mql5.com/18/182/codex-clipboard-f5a33853-a063-4c18-94f8-dfb327206314__1.png "XAUUSD Daily trend-condition example")](https://c.mql5.com/18/182/codex-clipboard-f5a33853-a063-4c18-94f8-dfb327206314.png "https://c.mql5.com/18/182/codex-clipboard-f5a33853-a063-4c18-94f8-dfb327206314.png")

[![AUDUSD H1 trend-condition example](https://c.mql5.com/18/182/codex-clipboard-4b52df64-07e0-45b0-9e42-30481fe648ea__1.png "AUDUSD H1 trend-condition example")](https://c.mql5.com/18/182/codex-clipboard-4b52df64-07e0-45b0-9e42-30481fe648ea.png "https://c.mql5.com/18/182/codex-clipboard-4b52df64-07e0-45b0-9e42-30481fe648ea.png")

[![TrendRegimeInspector v1.01 clean one-pane display on AUDUSD H1](https://c.mql5.com/18/182/codex-clipboard-1ddebdb2-5b2c-446d-b924-9b704e0d50a9__1.png "TrendRegimeInspector v1.01 clean one-pane display on AUDUSD H1")](https://c.mql5.com/18/182/codex-clipboard-1ddebdb2-5b2c-446d-b924-9b704e0d50a9.png "https://c.mql5.com/18/182/codex-clipboard-1ddebdb2-5b2c-446d-b924-9b704e0d50a9.png")

### What it displays

* **Trend score:** a signed -100 to +100 condition score.
* **Efficiency %:** Kaufman’s Efficiency Ratio, expressed as a percentage.
* **ADX:** the platform’s standard Average Directional Index.

### Calculation

Trend score = direction × 100 × efficiency × min(1, ADX / 50).

Direction is positive when price is above a rising moving average, negative when price is below a falling moving average, and neutral otherwise.

### How to read it

Green histogram bars meet the positive score threshold. Red bars meet the negative threshold. Grey bars are neutral or mixed. This is a condition filter, not a forecast or a buy/sell recommendation.

### Inputs

Moving-average period and method; ADX period; efficiency lookback; and strong-score threshold.

### Important

This indicator has no trading functions and uses standard MQL5 indicators only. Historical observations do not guarantee future behaviour. Validate any use for your own symbol, timeframe, broker conditions, and risk limits.
