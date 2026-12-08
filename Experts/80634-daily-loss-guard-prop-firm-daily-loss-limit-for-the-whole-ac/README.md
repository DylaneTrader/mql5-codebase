# Daily Loss Guard - prop-firm daily loss limit for the whole account

- **Catégorie** : Experts
- **Auteur** : [Volodymyr Bobal](https://www.mql5.com/en/users/cresceent)
- **Publié** : 2026-12-07T17:16Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80634
- **Fichiers** : `DailyLossGuard.mq5`

> Closes all positions and keeps the account flat for the rest of the day when equity falls a set percentage or amount below the start-of-day balance. Built for prop-firm daily loss rules.

## Description

Most prop firms close a challenge the moment equity drops a fixed share below the day's starting balance, usually 4-5%. Floating loss counts, not just closed trades. One bad news spike on an open position is enough. Daily Loss Guard watches equity every second and acts before the firm does.

How it works: at the start of each server day it stores the account balance. When equity falls by the set percentage or money amount below that balance, it closes every position, deletes pending orders and stays locked until the next server day. Anything opened later the same day, by hand or by another EA, is closed again. An optional daily profit target locks the day the same way.

Inputs: InpMaxLossPct - daily loss limit in % of the start-of-day balance (0 = off). InpMaxLossMoney - the same limit in account currency (0 = off). InpDayTargetPct - daily profit target in % (0 = off). InpCloseAtLimit - close positions when the limit is hit. InpBlockRestOfDay - close new trades for the rest of the day. InpMagic - work only with one magic number (-1 = all trades). InpAlert - alert and push notification.

Attach it to any one chart; it checks the whole account, all symbols. The chart comment shows the start-of-day balance, equity, day P/L and state.

Notes: set the limit a little tighter than the firm's rule (for example 4% against a 5% rule) because closing takes time and spread widens in fast markets. If the EA is restarted mid-day it takes the current balance as the start of the day. Check what time your firm resets the day; this guard uses the broker server day.![How the daily lock works](https://c.mql5.com/18/563/DailyLossGuard.png "How the daily lock works")
