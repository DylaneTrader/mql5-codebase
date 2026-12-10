# Fx_Snipers_Ergodic_CCI_Trigger

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:29Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22994
- **Fichiers** : `Fx_Snipers_Ergodic_CCI_Trigger.mq5`

> Indicator Fx Sniper's Ergodic CCI Trigger

## Description

Fx Sniper's Ergodic CCI Trigger is an ergodic CCI with triple smoothing, with a signal line.

It has seven adjustable parameters:

* **Period Q** - Q smoothing period
* **Period R** - R smoothing period
* **Period S** - S smoothing period
* **Trigger** - signal line period
* **Method** - calculation method
* **Overbought** - overbought level
* **Oversold** - oversold level

Calculations:

ECCI = (500.0 \* Var2c) / Var3

Trigger = AvgECCI

where:

Var3 = MA(Var2b, Period S, Method)

Var2c = MA(Var2, Period S, Method)

Var2b = MA(Var2a, Period R, Method)

Var2a = MA(AbsMom, Period Q, Method)

Var2 = MA(Var1, Period R, Method)

Var1 = MA(Mom, Period Q, Method)

Mom = Close - PrevClose

AbsMom = Abs(Mom)

AvgECCI = MA(ECCI, Trigger, Method)

![](https://c.mql5.com/18/289/Fx_Snipers_Ergodic_CCI_Trigger__1.png)
