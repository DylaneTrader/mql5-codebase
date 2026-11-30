# GDS Renko Donchian Demo EA

- **Catégorie** : Experts
- **Auteur** : [Andrey Goida](https://www.mql5.com/en/users/gavaav)
- **Publié** : 2026-09-06T14:30Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76813
- **Fichiers** : `GDS_Renko_Donchian_Demo_EA_v1_11.mq5`

> A small educational Expert Advisor showing how a classic Donchian breakout can be applied directly to completed Renko bricks.

## Description

[![GDS Renko Donchian Demo EA](https://c.mql5.com/18/183/Screenshot_78__1.png "GDS Renko Donchian Demo EA")](https://c.mql5.com/18/183/Screenshot_78.png "https://c.mql5.com/18/183/Screenshot_78.png")

[![GDS Renko Donchian Demo EA2](https://c.mql5.com/18/183/Screenshot_1__4.png "GDS Renko Donchian Demo EA2")](https://c.mql5.com/18/183/Screenshot_1__3.png "https://c.mql5.com/18/183/Screenshot_1__3.png")

How it works

- Classic fixed-size Renko is built internally from BID ticks.

- Reversals use the classic two-brick rule.

- The Donchian channel is calculated from the previous N completed Renko bricks.

- The current brick is excluded from the channel calculation, avoiding look-ahead.

- A bullish Renko brick closing above the previous Donchian high can trigger BUY.

- A bearish Renko brick closing below the previous Donchian low can trigger SELL.

- Positions close by TP, SL, opposite Donchian breakout, or maximum holding time.

- A short Renko cooldown can be used after an exit.

- One position per symbol.

- No external indicators, DLLs, custom symbols or offline Renko charts are required.

The EA is intended as an educational / Strategy Tester example. Public default parameters and a historical test example will be added only after a real-tick verification run.
