# RepaintCheck: does an indicator change its values after the bar closes?

- **Catégorie** : Experts
- **Auteur** : [Allan Aparece Ninal](https://www.mql5.com/en/users/allanninal)
- **Publié** : 2026-12-08T02:22Z
- **Mis à jour** : 2026-12-08T02:27Z
- **Source** : https://www.mql5.com/en/code/80718
- **Fichiers** : `RepaintCheck.mq5`

> A Strategy Tester helper that tells you if an indicator repaints. It stores each closed bar's value, reads it again on every tick and counts the bars that changed. It never trades.

## Description

I kept getting the same question on my product pages: "does it repaint?" A screenshot can't answer that. The chart you see after a reload is recalculated from scratch, so even an indicator that repaints looks perfect on history. RepaintCheck answers it with a test you can repeat, and it never opens a trade.

Run it in the Strategy Tester with **Every tick** or **Every tick based on real ticks**. Any symbol works; I use **EURUSD H1** for a quick first check (a few months of ticks take minutes) and then the timeframe I actually trade, because an indicator can behave differently on M1 and on D1. It works like this:

1. When a bar closes, it reads the indicator's buffer on that bar and stores the value with the bar's open time.
2. On every later tick it reads the last closed bars again (300 by default) and compares them with what it stored.
3. A closed bar whose value is now different is counted once as a repaint. The first changes are kept as examples.
4. When the test ends it prints one line in the Journal and writes repaint\_check\_<symbol>\_<timeframe>.csv  to the common Files folder ( Terminal\Common\Files ).

![The CSV report of both runs: 345 changed bars for ZigZag, 0 for the moving average, and the first ZigZag changes.](https://c.mql5.com/18/564/repaint-check-report__1.png "The CSV report of both runs: 345 changed bars for ZigZag, 0 for the moving average, and the first ZigZag changes.")

What I got on EURUSD H1, July to October 2026, every tick:

!["RepaintCheck on Examples\ZigZag, EURUSD H1: the low stored at a bar's close was later moved to a newer bar](https://c.mql5.com/18/564/repaint-check-zigzag-changes__2.png "\"RepaintCheck on Examples\ZigZag, EURUSD H1: the low stored at a bar's close was later moved to a newer bar")

* Examples\ZigZag , buffer 0: 2,933,976 ticks, 1,584 closed bars checked, **345 changed after the close**. The ZigZag sets a low on a bar's close and later moves it to a newer bar, so the old bar goes back to 0. It repaints, and that is how it is designed.
* Examples\Custom Moving Average , buffer 0: the same 2,933,976 ticks and 1,584 bars, **0 changed**. A moving average of closed prices cannot change after the close.

**Inputs**

* Indicator path: under MQL5\Indicators, for example Examples\ZigZag . The indicator runs with its default inputs.
* Buffer index to check: 0 is the first buffer. Look at the indicator's Data Window to find the one you want.
* Closed bars re-read on every tick: 300. More catches indicators that change old bars far back, but the test runs slower.
* Changes listed in the report: 20.

**What it does not check**

* Only one buffer, and only bars that have closed. An arrow that shows up on the forming bar and then disappears before the close is not counted here.
* Only the default inputs.
* Values that change when the chart's history is reloaded, as opposed to when new ticks arrive.

The equal test uses a tiny relative tolerance, so rounding noise in the last digit does not count as a change. EMPTY\_VALUE  is treated as its own value: a bar that was empty at the close and later got a value counts as a change. This is the basic idea behind the repaint test I run on my own indicators before I publish them.
