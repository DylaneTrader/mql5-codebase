# Breakeven and R-Trail Manager — break-even at +1R and R-multiple trailing for any trade

- **Catégorie** : Experts
- **Auteur** : [Shipra Gupta](https://www.mql5.com/en/users/sgupta30)
- **Publié** : 2026-11-18T07:45Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79740
- **Fichiers** : `BreakevenTrailManager.mq5`

> Utility EA that moves the stop to break-even plus a small lock once a trade reaches +X R, then trails it N R behind price. Manual trades or any EA by magic number. Never opens trades and never widens a stop.

## Description

[![](https://c.mql5.com/18/561/01_main__5.png)](https://c.mql5.com/18/561/01_main__4.png "https://c.mql5.com/18/561/01_main__4.png")

## Why manage in R

R is the initial stop distance of a trade. Settings in R mean the same thing on gold at $1,800 and at $4,500, on Bitcoin and on EURUSD. You set the rule once and it scales with every trade.

## Effect of break-even

[![](https://c.mql5.com/18/561/02_effect__1.png)](https://c.mql5.com/18/561/02_effect.png "https://c.mql5.com/18/561/02_effect.png")

In the author's Bitcoin breakout tests, moving the stop to break-even at +1R was the most effective single change. The win rate rose from about 20% to about 50%, and the longest losing streak fell from 16–21 trades to 8–9. Many would-be losers became small scratch trades, and the big winners were not touched.

## Logic

[![](https://c.mql5.com/18/561/03_logic__1.png)](https://c.mql5.com/18/561/03_logic.png "https://c.mql5.com/18/561/03_logic.png")

1. When the manager first sees a position with a stop, it stores R = |open − SL| in a terminal global variable keyed by the ticket. The value survives terminal restarts and later stop changes.
2. When the reference price reaches **+BE R**, the stop moves to entry ± **Lock R**.
3. When it reaches **+Trail start R**, the stop trails **Trail R** behind the reference price.
4. The stop only ever moves in the trade's favour.

The reference price is the **close of the last completed bar** of the chosen timeframe (default H1), which is how most backtests evaluate exits. It can also use the live bid/ask.

double gainR=(is\_buy?px-open:open-px)/R; if(gainR>=InpBE\_R) // break-even + lock new\_sl=is\_buy?MathMax(sl,open+InpLock\_R\*R):MathMin(sl,open-InpLock\_R\*R); if(InpTrailStartR>0 && gainR>=InpTrailStartR) // R trail new\_sl=is\_buy?MathMax(new\_sl,px-InpTrail\_R\*R):MathMin(new\_sl,px+InpTrail\_R\*R);

## Inputs

| Input | Default | Description |
| --- | --- | --- |
| Magic filter | −1 | −1 all trades, 0 manual only, or one magic number |
| Only chart symbol | true | Restrict to the chart symbol |
| Break-even trigger | 1.0 R | Distance that triggers break-even |
| Locked profit | 0.1 R | Profit locked at break-even |
| Trail start | 2.0 R | 0 = no trailing |
| Trail distance | 2.0 R | Distance behind price |
| Closed bars only | true | Evaluate once per bar |
| Bar timeframe | H1 | Timeframe for the closed-bar check |

## Safety

* Positions without a stop are ignored, because R cannot be defined.
* Stops level and freeze level are checked before every change, prices are rounded to the tick size, and unchanged stops are never sent (no error 10025).
* Global variables of closed positions are cleaned every 30 seconds.

**Author:** [Shipra Gupta (SGupta30)](/en/users/sgupta30) · the author's gold and Bitcoin EAs include break-even and R-based exits built in.
