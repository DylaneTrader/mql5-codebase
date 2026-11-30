# Gold Trend Breakout Lite — educational XAUUSD trend-following EA

- **Catégorie** : Experts
- **Auteur** : [Shipra Gupta](https://www.mql5.com/en/users/sgupta30)
- **Publié** : 2026-11-18T06:05Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79733
- **Fichiers** : `GoldTrendBreakoutLite.mq5`

> Open-source gold EA built on XAUUSD's multi-day trend persistence: H1 Donchian breakout in the direction of the D1 EMA slope, 3×ATR hard stop, break-even at +1R. Fixed lot, one position, no grid, no martingale.

## Description

[![](https://c.mql5.com/18/561/01_main__3.png)](https://c.mql5.com/18/561/01_main__2.png "https://c.mql5.com/18/561/01_main__2.png")

## Strategy

| Element | Rule |
| --- | --- |
| Trend | D1 EMA(100) rising over the last 3 completed days → longs only; falling → shorts only |
| Entry | H1 close above the highest high of the previous 120 bars (long), or below the lowest low (short) |
| Stop | 3 × ATR(14) H1, sent with the order |
| Management | When an H1 bar closes at +1R, the stop moves to entry + 0.1R |
| Exit | Stop (initial or break-even). No take-profit: winners run |
| Size | Fixed lot, default 0.01 |

## Flow

[![](https://c.mql5.com/18/561/02_research_robustness__1.png)](https://c.mql5.com/18/561/02_research_robustness.png "https://c.mql5.com/18/561/02_research_robustness.png")

The EA makes one decision per closed H1 bar. With no position open, it checks the trend and the breakout. With a position open, it only checks break-even. Every order passes a hygiene gate: trade permissions, volume step and limits, stops level, free margin, and a 60-second cooldown after a failed order.

```
void OnTick()
  {
   datetime b=iTime(_Symbol,TF,0);
   if(b==0 || b==g_last_bar) return;   // once per closed H1 bar
   g_last_bar=b;
   ulong tk;
   if(MyPosition(tk)) ManageBE(tk);    // break-even only
   else               TryEntry();      // trend + Donchian breakout
  }
```

## Background

[![](https://c.mql5.com/18/561/03_flow__1.png)](https://c.mql5.com/18/561/03_flow.png "https://c.mql5.com/18/561/03_flow.png")

The logic follows the author's XAUUSD research. A research version with risk-based sizing and a trailing stop stayed profitable under triple costs, a one-bar-late entry, M5 fill checks and yearly walk-forward re-optimisation (2010–2026). This Lite version deliberately leaves out risk sizing, trailing and extra engines so the core idea is easy to read and modify.

## Inputs

[![](https://c.mql5.com/18/561/04_inputs__3.png)](https://c.mql5.com/18/561/04_inputs__2.png "https://c.mql5.com/18/561/04_inputs__2.png")

## Testing

* Symbol XAUUSD, any chart timeframe (the EA uses H1 internally). Model "Every tick based on real ticks" or "1 minute OHLC".
* Test from 2012 or earlier, so the 2013–2015 bear market is included.
* Expect a 30–40% win rate with a few large winners. That is normal for trend following.
* OnTester() returns net profit / relative balance drawdown for optimisation.

## Disclaimer

Educational code. Trading leveraged gold carries a high level of risk, and past performance does not guarantee future results. Test on a demo account first.

**Author:** [Shipra Gupta (SGupta30)](/en/users/sgupta30) · fully featured gold EAs (multi-engine, risk profiles, drawdown governor) are in the author's Market profile.
