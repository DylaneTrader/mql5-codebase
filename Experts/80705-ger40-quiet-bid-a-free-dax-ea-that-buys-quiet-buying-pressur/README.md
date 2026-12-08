# GER40 Quiet Bid: a free DAX EA that buys quiet buying pressure

- **Catégorie** : Experts
- **Auteur** : [Tomasz Wojciech Forszpaniak](https://www.mql5.com/en/users/tomekforszpania)
- **Publié** : 2026-12-07T17:33Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80705
- **Fichiers** : `GER40_QuietBid.mq5`

> This is a free, execution only EA for the DAX 40 on H1. It looks for one specific situation in the evening session: a quiet market where buyers have been steadily in control, while price hasn't run too far above its average. When all three line up, it buys.

## Description

### **GER40 Quiet Bid: a free DAX EA that buys quiet buying pressure**

This is a free, execution only EA for the DAX 40 on H1. It looks for one specific situation in the evening session: a quiet market where buyers have been steadily in control, while price hasn't run too far above its average. When all three line up, it buys.   
  
**Backtest results:   
[![Backtest](https://c.mql5.com/18/563/Skwrmbild_2026-12-07_181904.png "Backtest")](https://c.mql5.com/18/563/Skirmbild_2026-12-07_181904.png "https://c.mql5.com/18/563/Skirmbild_2026-12-07_181904.png")**

**The rule**

All three must be true on the bar that just closed:

1. **Not stretched.** The close is less than 2 standard deviations above its 80 bar average.
2. **A quiet market.** The average tick volume of the last 252 bars is below the "Quiet market" limit.
3. **Buyers in control.** Each bar's tick volume counts as buying when the bar closed in the upper half of its range, and as selling when it closed in the lower half. Over the last 20 bars, the buying must clearly outweigh the selling: a score above 0.6.

  

**When it trades**

Monday to Friday. Signal bars open between 17:00 and 20:59 server time, and the entry is on the next bar, between 18:00 and 21:00. Everything closes at 23:00 server time, so it never holds overnight and never pays swap. Stop loss is 4 ATR and take profit is 1.5 ATR. Expect a high win rate with bigger losing trades. It only buys.

**Before you use it**

Condition 2 uses tick volume, and every broker counts tick volume differently. The limit of 2520 was measured on a "New York close" broker feed. At the end of every test, the Journal prints the average tick volume on your broker. If yours is very different, adjust the "Quiet market" input to match. The full source code is included, so you can test it, change it and build on it.

**One edge is not a portfolio**

I don't trade this EA on its own. A single edge like this one has good months and long quiet months, and it can stop working without warning. That's the problem I built **Orangutang Portfolio EA** to solve.

It runs **25 edges in one EA**, across stock indices, gold and FX. Each edge has its own market, its own hours and its own rule, so when one goes quiet the others keep working. That makes the equity curve much smoother than any single strategy can give you. You choose the risk level yourself, from a fixed lot up to compounding.

It also comes with a gift. Every buyer gets **Orangutang Gold EA** for free, a separate 5 edge gold strategy, and it includes the **full source code**. You can read every rule, change it and build on it, the same way you can with this free EA.

For less than $80 you get all 25 edges plus a second EA with its source code, and you pay once and keep it. You'll find it on my MQL5 profile under **Orangutang Portfolio EA**. If you like how this free EA is built, the Portfolio is what I actually run.

*Shared for education and research. Backtest and stress test results do not guarantee future performance. Only trade with money you can afford to lose.*
