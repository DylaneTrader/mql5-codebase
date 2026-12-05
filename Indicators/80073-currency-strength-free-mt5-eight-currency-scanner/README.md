# Currency Strength Free MT5 - Eight Currency Scanner

- **Catégorie** : Indicators
- **Auteur** : [Sondang Manik](https://www.mql5.com/en/users/fxliner)
- **Publié** : 2026-11-25T21:28Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80073
- **Fichiers** : `Currency_Strength_Free.mq5`

> Free MT5 dashboard comparing eight major-currency strengths and ranking up to 28 FX pairs from completed candles. Includes broker-prefix/suffix detection, synchronization checks, chart navigation and eight output buffers. Independent MIT-licensed source; no trading operations.

## Description

![](https://c.mql5.com/18/562/CSFree_CodeBase_Dashboard_750x500__1.png)

## Currency Strength Free for MetaTrader 5

Currency Strength Free is an original standalone MQL5 indicator for comparing the eight major currencies (EUR, USD, GBP, JPY, CHF, AUD, CAD and NZD). It combines data from up to 28 forex crosses into an on-chart currency-strength panel and a ranked list of pairs. Its purpose is to help traders understand recent relative momentum and select charts for further research—not to provide entry, exit or profit forecasts.

## How the calculations work

For each available pair, the indicator reads the completed candles on your selected analysis timeframe. It calculates the logarithmic change over the lookback period and scales that change by the variation of the intervening closed-bar returns. The base currency receives the resulting signed contribution; the quote currency receives the opposite contribution. Each currency's contributions are averaged over its valid pair coverage, converted to a 0–100 scale around 50, and ranked. Larger differences between two currency scores appear higher in the pair-ranking panel.

The scale describes the model's relative momentum, not the likelihood of a winning transaction. Positive and negative pair gaps indicate which component currency has the higher score. Scores can change when source bars change or when missing broker history finishes loading.

## Features

* Eight individually colored currency-strength bars, ranked from stronger to weaker.
* Up to 28 supported pairs with a relative-strength gap and a base/quote-strength explanation.
* One independently configurable analysis timeframe and a closed-bar lookback.
* Automatic identification of common broker symbol prefixes and suffixes, with an optional preferred suffix.
* Readiness information showing discovered and synchronized pairs; data-gap and stale-quote notices.
* Previous/Next navigation for the pair list and a compact fallback for small chart windows.
* Eight indicator buffers carrying the latest currency-strength snapshot for further study; these buffers are not a historical backfill.
* No trading functions, DLL imports, external accounts, or subscription requirements.

## Setup

1. Download the source file to the MetaTrader 5 Indicators directory through CodeBase/MetaEditor and compile it, or open and compile the downloaded .mq5 file directly.
2. Attach Currency Strength Free to a chart and allow the terminal to synchronize the histories of the available forex pairs.
3. Adjust **InpTimeframe** (default H1) and **InpLookbackBars** (default 12) to match the observation horizon you wish to study.
4. Use **InpMinimumPairs** (default 20) to control when the dashboard may label its data context READY, and **InpPreferredSuffix** when your broker's preferred symbol naming requires it.
5. Read the strongest/weakest currency panel first, then examine the ranked pair list and the currently synchronized-pair count before evaluating a possible trading setup independently.

## Data and testing notes

Partial coverage is labeled instead of being presented as complete. If some broker pairs cannot be identified or their closed-bar timestamps do not align, the dashboard will show the available information with a data warning. Live quote age is informational; weekend or closed-market data should not be interpreted as a live trading signal. A larger chart gives a more readable dashboard.

This standalone edition includes a single .mq5 source file and does not depend on private modules or auxiliary files. The source includes an MIT license notice. It was compiled in MetaEditor without errors or warnings and smoke-tested with 28/28 synchronized pairs on MetaQuotes-Demo; this does not guarantee equivalent coverage at every broker. No orders were sent during testing. Research and education only; no trading outcome is guaranteed.
