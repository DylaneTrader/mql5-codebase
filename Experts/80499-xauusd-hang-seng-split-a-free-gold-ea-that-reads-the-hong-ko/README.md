# XAUUSD Hang Seng Split: a free gold EA that reads the Hong Kong market

- **Catégorie** : Experts
- **Auteur** : [Tomasz Wojciech Forszpaniak](https://www.mql5.com/en/users/tomekforszpania)
- **Publié** : 2026-12-04T13:57Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80499
- **Fichiers** : `XAUUSD_HangSengSplit.mq5`

> This is a free, execution only EA for gold on M15. It compares gold with the Hang Seng (HK50). When gold has split far away from it, the EA trades in the direction of that split, but only while gold itself is calm and hasn't already made the move.

## Description

### **XAUUSD Hang Seng Split: a free gold EA that reads the Hong Kong market**

This is a free, execution only EA for gold on M15. It compares gold with the Hang Seng (HK50). When gold has split far away from it, the EA trades in the direction of that split, but only while gold itself is calm and hasn't already made the move.   
  
**Backtest results:**  
[![Results](https://c.mql5.com/18/563/Skcrmbild_2026-12-04_144837.png "Results")](https://c.mql5.com/18/563/Skirmbild_2026-12-04_144837.png "https://c.mql5.com/18/563/Skirmbild_2026-12-04_144837.png")  
  

**The rule**

All four must be true on the bar that just closed:

1. Calm gold. Ulcer index(14) below 0.2. Gold has barely pulled back from its 14 bar high.
2. Split from the Hang Seng. The z score of gold against HK50 over 240 bars is above +1.5 for a long, or below −1.5 for a short.
3. The move hasn't happened yet. The 10 bar change is below +0.05% for a long, or above −0.05% for a short.
4. Not stretched. The close is no more than 0.5 ATR below its 20 bar average for a long, or 0.5 ATR above it for a short.

**When it trades**

Monday to Friday. Signal bars open between 12:00 and 16:59 server time, and the entry is on the next bar. Everything closes at 17:00 server time, so it never holds overnight and never pays swap. Stop loss is 4 ATR and take profit is 2.5 ATR, so expect a high win rate with bigger losing trades.

**Before you use it**

Download HK50 M15 history in the tester first, or condition 2 has no data. If your broker names HK50 differently, type the name into the HK50 symbol input. The full source code is included, so you can test it, change it and build on it.

**One edge is not a portfolio**

I don't trade this EA on its own. A single edge like this one has good months and long quiet months, and it can stop working without warning. That's the problem I built **Orangutang Portfolio EA** to solve.

It runs **25 edges in one EA**, across stock indices, gold and FX. Each edge has its own market, its own hours and its own rule, so when one goes quiet the others keep working. That makes the equity curve much smoother than any single strategy can give you. You choose the risk level yourself, from a fixed lot up to compounding.

It also comes with a gift. Every buyer gets **Orangutang Gold EA** for free, a separate 5 edge gold strategy, and it includes the **full source code**. You can read every rule, change it and build on it, the same way you can with this free EA.

For less than $80 you get all 25 edges plus a second EA with its source code, and you pay once and keep it. If you'd rather try it first, you can rent it for 3, 6 or 12 months.

You'll find it on my MQL5 profile under **Orangutang Portfolio EA**. If you like how this free EA is built, the Portfolio is what I actually run.

> *Shared for education and research. Backtest and stress test results do not guarantee future performance. Only trade with money you can afford to lose.*
