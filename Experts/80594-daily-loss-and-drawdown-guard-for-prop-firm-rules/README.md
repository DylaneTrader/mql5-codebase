# Daily Loss and Drawdown Guard for prop-firm rules

- **Catégorie** : Experts
- **Auteur** : [Dhashan Naidoo](https://www.mql5.com/en/users/dhashan)
- **Publié** : 2026-12-10T09:58Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80594
- **Fichiers** : `DrawdownGuardDemo.mq5`, `DrawdownGuard.mqh`

> A guard class for prop-firm rules. It measures daily, weekly and total drawdown from equity and stops new trades when a limit is reached. State is stored in GlobalVariables, so a restart or VPS reboot does not reset the day. Optional one-time close of the EA's positions by magic number. Usage: include DrawdownGuard.mqh, call Init() in OnInit and Refresh() at the start of OnTick; false means a limit is hit. Limits are percentages and 0 disables a check. Drawdown is equity-based and the day and week follow server time; deposits shift the baseline. The demo EA prints a status line on the chart. Compiled with 0 errors and 0 warnings.

## Description

Most EAs fail a prop-firm evaluation on one rule: they keep trading after the daily loss limit is hit. This guard is a small, readable class you add to any EA to stop that from happening.

What it tracks

- Daily drawdown — from the equity at the start of the server day.

- Weekly drawdown — from the equity at the start of the server week (Monday 00:00).

- Total drawdown — from the highest equity the account has ever reached in this EA's session.

Each limit is a percentage. Set a limit to `0` to switch that check off.

What it does on breach

`Refresh()` returns `false` as soon as a limit is reached, so the EA simply does not open new trades. Optionally it closes the positions that belong to the EA's magic number once, so the account stops losing while the trader decides what to do.

State survives restarts

The day start, week start and high-water mark are stored in terminal GlobalVariables, keyed by account number and magic number. A terminal restart, a recompile or a VPS reboot does not reset the day's loss to zero — which is exactly the mistake that turns a small loss into a failed challenge. Two EAs with different magic numbers keep separate state.

Usage

```mql5

#include "DrawdownGuard.mqh"

CDrawdownGuard guard;

int OnInit()

{

guard.Init("DDG", 3.0, 6.0, 10.0, true, 20260001);

return(INIT\_SUCCEEDED);

}

void OnTick()

{

if(!guard.Refresh())

return; // a limit is reached: no new trades

// your entry logic here

}

```

The demo EA in the archive prints the live readings on the chart:

`Equity 10042.18 | day 0.84% | week 2.10% | total 4.35% | trading allowed`

Inputs

| Input | Meaning |

|---|---|

| Daily / weekly / total limit | Percent, `0` disables the check |

| Close on breach | Close this EA's positions once when a limit is hit |

| Magic number | Which positions belong to this EA |

| Slippage | Passed to CTrade for the close |

Limitations, stated plainly

- Drawdown is measured on equity, not balance. Floating losses count, which is what prop firms measure.

- The day and week follow server time, which is normally the broker's time, not your local time.

- A deposit or withdrawal changes equity and therefore the percentages. If you fund or withdraw mid-day, call `Reset()` deliberately, or accept the shifted baseline.

- GlobalVariables live in the terminal installation. Moving to a different terminal or VPS starts a fresh baseline.

- It is a guard, not a strategy: it does not place, size or manage trades.

Tested

Compiled on MetaEditor 5 with 0 errors and 0 warnings. The logic is intentionally small so it can be read and audited in a few minutes.![Drawdown guard status line](https://c.mql5.com/18/563/screenshot__2.png "Drawdown guard status line")
