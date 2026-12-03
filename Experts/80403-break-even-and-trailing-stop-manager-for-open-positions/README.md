# Break-Even and Trailing Stop Manager for Open Positions

- **Catégorie** : Experts
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-12-02T23:35Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80403
- **Fichiers** : `BreakEvenTrailingManager.mq5`

> Utility Expert Advisor that moves the stop loss of open positions to break-even and then trails it by a fixed pip distance or an ATR multiple. It never opens trades.

## Description

This Expert Advisor does not open any trades. It watches the positions that are already open on the account, whether they were opened manually, from the mobile terminal or by another Expert Advisor, and manages only their stop loss. The take profit of each position is kept unchanged.

The logic has two stages. When a position gains the number of pips set in the break-even trigger, its stop loss is moved to the open price plus a small locked profit. After that the trailing stop follows the price at a fixed distance in pips or at a multiple of ATR, and the stop loss is moved only in the direction of profit.

![](https://c.mql5.com/18/563/cb5_BreakEvenTrailingManager.png)

Fig. 1. The manager attached to a EURUSD H1 chart

### Input parameters

* **InpAllSymbols** - manage positions of all symbols (true) or only of the chart symbol (false).
* **InpMagic** - manage only positions with this magic number; 0 means all positions.
* **InpUseBreakEven** - enable the break-even stage.
* **InpBETriggerPips** - profit in pips that moves the stop loss to break-even.
* **InpBELockPips** - profit in pips locked in when the stop loss is moved to break-even.
* **InpUseTrailing** - enable the trailing stop.
* **InpTrailMode** - trailing distance as fixed pips or as an ATR multiple.
* **InpTrailPips** - trailing distance in pips for the fixed mode.
* **InpATRPeriod** and **InpATRMultiplier** - ATR period and multiplier for the ATR mode (the ATR is read on the chart timeframe).
* **InpStepPips** - the stop loss is moved only when it improves by at least this many pips, which reduces the number of modification requests.

### How to use it

Attach the Expert Advisor to one chart and allow algorithmic trading. For a single symbol keep InpAllSymbols set to false. To protect positions on several symbols from one chart, set it to true; the timer runs every second, so positions on other symbols are managed even when the chart symbol has no new ticks.

One pip is 10 points on 3 and 5 digit quotes and 1 point on other symbols. Before each modification the new stop loss is checked against the stops level of the symbol, so requests that the server would reject are not sent. The trailing stop starts only when the new stop loss is beyond the open price.
