# Giano Session Range Breakout EA

- **Catégorie** : Experts
- **Auteur** : [Alessandro Lupi](https://www.mql5.com/en/users/alessandro.lupi)
- **Publié** : 2026-11-16T22:36Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79679
- **Fichiers** : `GianoRangeBreakout.mq5`, `GianoRangeBreakout_Logic.mqh`

> Night session range breakout for XAUUSD: one decision per day, a hash-chained journal written before every order, and safe recovery after restarts.

## Description

![](https://c.mql5.com/18/561/GianoRangeBreakout_rule__1.png)

**Giano Session Range Breakout EA** is an Expert Advisor that trades the breakout of the night session range on XAUUSD. It takes one decision per day with a fixed volume. No martingale, no grid, no averaging.

**How it works (broker server time)**

1. **Range:** high and low of the M1 bars from 01:00 to 06:00. The range counts only if at least 30 of the 60 five-minute slots have quotes.
2. **Breakout:** the first M15 bar, opened between 06:15 and 21:30, that closes above the high (buy) or below the low (sell). The first breakout decides the day. There is no second attempt.
3. **Entry:** at the first quote after that bar closes. The stop loss goes on the opposite side of the range. The take profit goes one range size beyond the broken side. If the price is already past the target, the day is skipped.
4. **Exit:** stop loss, take profit, or a close from 22:00.

**Execution safety**

* Every decision is written to a hash-chained journal (CSV in MQL5\Files) **before** the order is sent.
* After a restart, the EA rebuilds its state from the journal, positions, orders and deals. It never sends a second entry for the same day.
* If the EA starts after the breakout bar has closed, it does not enter late.
* A lost server reply is marked "uncertain" and resolved from the trade history, never by sending again.
* If the journal is missing or corrupted, the EA takes no new entry that day. Open positions are still managed.
* Prices are handled as whole numbers of ticks, so there is no rounding at half a tick.
* Before sending, the EA checks volume limits, stop distance and free margin.

**Inputs**

* **InpLots** – fixed volume in lots (default 0.01).
* **InpMagic** – magic number (default 20261029). Use a different value on each chart.
* **InpSaveExitTicks** – save the BID/ASK ticks around each SL/TP exit to a CSV file (default false).

**Notes**

* All times are broker server time. The rule was designed on a server at GMT+2 in winter and GMT+3 in summer. On other servers the session hours shift.
* Recommended symbol and timeframe: XAUUSD, M15 chart (any timeframe works). Designed and tested on a hedging account.
* In the Strategy Tester each run starts with an empty journal. "Every tick based on real ticks" gives the most faithful results.
* Files: GianoRangeBreakout.mq5 (Experts) and GianoRangeBreakout\_Logic.mqh (Include\GianoRangeBreakout).

**Disclaimer**

This is research code. Our own out-of-sample results do not show a proven edge. It is shared as a clean, tested example of a breakout EA with a safe execution layer. Test it on a demo account first. Trading involves risk of loss.
