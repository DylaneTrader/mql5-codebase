# Swap Cost Panel — tonight's rollover cost for every open position

- **Catégorie** : Indicators
- **Auteur** : [Shipra Gupta](https://www.mql5.com/en/users/sgupta30)
- **Publié** : 2026-11-18T13:22Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79760
- **Fichiers** : `SwapCostPanel.mq5`

> On-chart panel that estimates tonight's swap for each open position in account currency, marks the triple-swap day, and compares it with the cost of closing before rollover and re-opening after (spread + commission).

## Description

[![](https://c.mql5.com/18/561/01_main__15.png)](https://c.mql5.com/18/561/01_main__14.png "https://c.mql5.com/18/561/01_main__14.png")

## Why it matters

[![](https://c.mql5.com/18/561/02_swap_over_time__1.png)](https://c.mql5.com/18/561/02_swap_over_time.png "https://c.mql5.com/18/561/02_swap_over_time.png")

Swing systems on gold, indices and crypto hold positions for days or weeks. With interest rates high, long swaps add up every night. In one of the author's broker tests, swap took 15–18% of a Bitcoin EA's gross profit. Most traders only notice at the end of the month.

## What the panel shows

| Column | Meaning |
| --- | --- |
| Symbol, B/S, lots | The position |
| Swap | Tonight's estimate in account currency; **x3** on the triple-swap day |
| hop | Cost of closing and re-opening: spread from OrderCalcProfit + commission |
| Verdict | **HOP +X** when the swap costs more than the hop, otherwise **hold** |
| TOTAL | Sum of tonight's swaps |

Colours: green = swap earned, red = swap paid, orange = paid and worth hopping.

## Swap modes supported

[![](https://c.mql5.com/18/561/03_modes__1.png)](https://c.mql5.com/18/561/03_modes.png "https://c.mql5.com/18/561/03_modes.png")

| Mode | Calculation |
| --- | --- |
| Points | swap points × point value × lots |
| Deposit currency | swap × lots |
| Interest (current or open price) | notional × annual % / 360 |
| Other modes | shown as n/a |

case SYMBOL\_SWAP\_MODE\_POINTS: return(rate\*PointValue(s)\*lots); case SYMBOL\_SWAP\_MODE\_CURRENCY\_DEPOSIT: return(rate\*lots); // triple swap: SymbolInfoInteger(s,SYMBOL\_SWAP\_ROLLOVER3DAYS)

## Inputs

| Input | Default | Description |
| --- | --- | --- |
| Commission per lot | 0.0 | Round-trip commission in account currency |
| X / Y offset | 12 / 40 | Panel position |
| Background | dark | Panel colour |
| Max rows | 12 | Positions listed |

## Notes

The result is an estimate based on the symbol's current swap settings. Brokers can change swap rates at any time, and some use a different day convention.

**Author:** [Shipra Gupta (SGupta30)](/en/users/sgupta30) · the author's *SwapHop* utility on the MQL5 Market automates this: it closes positions shortly before rollover when that is cheaper and re-opens them afterwards with the same SL/TP.
