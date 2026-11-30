# Executor AO

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-18T19:09Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22613
- **Fichiers** : `Executor_AO.mq5`

> Expert Advisor based on iAO (Awesome Oscillator, AO)

## Description

**Author of the idea**: [Alex](/en/users/executer1 "Alex (Executer1)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

Expert Advisor based on iAO (Awesome Oscillator, AO). The EA works on netting and hedging accounts. The market entry/exit conditions are checked only when a new bar appears.

**Market entry conditions**

There should be no open positions, bar #0 indent from zero should be at the **Minimum indent AO from "0.0"** distance. In addition, the indicator should have a bend:

* BUY signal: AO #0 > AO #1 && AO #1 < AO #2
* SELL signal: AO #0 < AO #1 && AO #1 > AO #2
