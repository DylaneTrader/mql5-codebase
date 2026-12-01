# NeuroNirvamanEA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T11:06Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20708
- **Fichiers** : `NeuroNirvamanEA.mq5`, `laguerre_plusdi.mq5`, `silvertrend_signal.mq5`

> The trading system is based on a simple neural network.

## Description

**Idea by**: [Gabriel Mejia](/en/users/nirvaman "Gabriel Mejia (nirvaman)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The trading system is based on a simple neural network. A similar code based on a bilayer neural network: [MTC Сombo](/en/code/16762 "MTC Сombo - an Expert Advisor for MetaTrader 5").

The EA uses indicators [Laguerre\_PlusDi](/en/code/2308 "Laguerre_PlusDi - an indicator for MetaTrader 5") (located in a separate window in the picture) and [SilverTrend\_Signal](/en/code/459 "SilverTrend_Signal - an indicator for MetaTrader 5") (located in the main chart):

![NeuroNirvamanEA](https://c.mql5.com/18/284/NeuroNirvamanEA__1.png "NeuroNirvamanEA")

Before using it, the three optimization stages must be passed!

All optimization stages are performed in the "1 minute OHLC" mode.

### Step 1

Set parameter **Pass** to **1** - this is the key condition. At this stage, such parameters are optimized (please note columns "Start", "Step", and "End")

![NeuroNirvamanEA step 1](https://c.mql5.com/18/284/2018-05-11_13h22_46__1.png "NeuroNirvamanEA step 1")

### Step 2

Set parameter **Pass** to **2** - this is the key condition. Then unflag all the parameters that have been optimized at Step 1. At Step 2, such parameters are optimized (please note columns "Start", "Step", and "End")

![NeuroNirvamanEA step 2](https://c.mql5.com/18/284/2018-05-11_13h27_40__1.png "NeuroNirvamanEA step 2")

### Step 3

Set parameter **Pass** to **3** - this is the key condition. Then unflag all the parameters that have been optimized at Step 2. At Step 3, such parameters are optimized (please note columns "Start", "Step", and "End")

![NeuroNirvamanEA step 3](https://c.mql5.com/18/284/2018-05-11_13h35_40__1.png "NeuroNirvamanEA step 3")

Upon optimization, leave parameter **Pass** set to **3** and unflag the parameters optimized at Step 3. The EA is ready to go.
