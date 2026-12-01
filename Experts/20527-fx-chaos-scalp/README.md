# FX-CHAOS_SCALP

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:02Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20527
- **Fichiers** : `FX-CHAOS_SCALP.mq5`, `ZigZag_on_Fractals.mq5`

> The FX-CHAOS_SCALP trading strategy.

## Description

**Idea by**: [Pavel](/en/users/fx-chaos "Pavel (FX-CHAOS)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The FX-CHAOS\_SCALP trading strategy. No more than one position is in the market at a time. The EA uses the [ZigZag on Fractals](/en/code/20524 "ZigZag on Fractals - an indicator for MetaTrader 5") indicator, a ZigZag based on fractals.

when referring from the EA to the ZigZag on Fractals indicator data, the data should be taken from bar #3, while it is useless to take indicator data from bars #2, #1, and #0, since the ZigZag on Fractals indicator does not plot on them:

![FX-CHAOS_SCALP Use only](https://c.mql5.com/18/284/FX-CHAOS_SCALP_Use_only__1.png "FX-CHAOS_SCALP Use only")

### Inputs

* **Lots** - the size of the position to be opened;
* **Stop Loss** - Stop Loss;
* **Take Profit** - Take Profit;
* **magic number** - the unique EA identifier;
* **slippage** - slippage.

Exemplary test on real ticks, for GBPUSD,H1:

![FX-CHAOS_SCALP](https://c.mql5.com/18/284/FX-CHAOS_SCALP__1.png "FX-CHAOS_SCALP")
