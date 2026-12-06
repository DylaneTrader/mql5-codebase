# Risk Lot Panel — drag the stop line, read the lot size for your risk percentage

- **Catégorie** : Indicators
- **Auteur** : [Shipra Gupta](https://www.mql5.com/en/users/sgupta30)
- **Publié** : 2026-11-18T05:37Z
- **Mis à jour** : 2026-11-18T06:00Z
- **Source** : https://www.mql5.com/en/code/79732
- **Fichiers** : `RiskLotPanel.mq5`

> On-chart position-size calculator. Drag the stop line (and optional target line) and the panel shows lots for your risk %, money at risk and reward:risk. Uses OrderCalcProfit, so it is correct for gold, indices, crypto, FX and any account currency.

## Description

[![](https://c.mql5.com/18/561/01_main__1.png)](https://c.mql5.com/18/561/01_main.png)

## How to use

1. Attach the indicator. A red **STOP** line appears 3 × ATR below the price and a green **TARGET** line at 2 R.
2. Drag the STOP line to where your stop belongs. Put it above the price for a sell.
3. Read **LOTS** in the panel and enter that size in your order.

The panel updates every second and immediately when a line is dragged.

| Panel row | Meaning |
| --- | --- |
| Risk | Risk % and the money it represents |
| Entry | Ask for a buy, bid for a sell |
| Stop | Stop price and distance in points |
| 1 lot loses | Money lost by 1.00 lot between entry and stop |
| LOTS | Size rounded **down** to the volume step (raw value in brackets) |
| At risk | Money actually at risk at that size |
| Target | Reward:risk of the target line |

## Why it is correct on gold

[![](https://c.mql5.com/18/561/02_lots_vs_stop__1.png)](https://c.mql5.com/18/561/02_lots_vs_stop.png "https://c.mql5.com/18/561/02_lots_vs_stop.png")

Pip-value formulas break on gold and CFDs: contract sizes differ between brokers (100 oz, 10 oz, 1 oz), profit currencies differ, and the account may be in EUR, GBP or INR. The panel asks the terminal with OrderCalcProfit() how much 1 lot loses between entry and stop, using the broker's own contract specification.

```
double LossPerLot(const ENUM_ORDER_TYPE t,const double entry,const double sl)
  {
   double p=0.0;
   if(!OrderCalcProfit(t,_Symbol,1.0,entry,sl,p)) return(0.0);
   return(MathAbs(p));
  }
// lots = equity * risk% / 100 / LossPerLot(...), rounded down to SYMBOL_VOLUME_STEP
```

## Stop distance and size

[![](https://c.mql5.com/18/561/03_formula__1.png)](https://c.mql5.com/18/561/03_formula.png "https://c.mql5.com/18/561/03_formula.png")

A wider stop gives a smaller size; the money at risk stays the same. If the minimum lot would already risk more than your budget, the panel shows **0.00** in red: the stop is too wide for that account size.

## Inputs

| Input | Default | Description |
| --- | --- | --- |
| Risk per trade, % | 0.50 | Risk per trade |
| Risk base | Equity | Equity or balance |
| Initial stop, ATR × | 3.0 | Where the stop line first appears |
| ATR timeframe | H1 | ATR timeframe |
| Show target line | true | Reward:risk line |
| Initial target, R | 2.0 | Where the target line first appears |
| Panel X / Y, colours | — | Layout |

**Author:** [Shipra Gupta (SGupta30)](/en/users/sgupta30) · the author's Market EAs size every trade this way, with a hard stop on every position.
