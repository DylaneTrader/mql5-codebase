# Brakeout_Trader_v1

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-22T16:06Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17582
- **Fichiers** : `Brakeout_Trader_v1.mq5`

> The Expert Advisor opens a deal in the breakout direction. Lot calculation depending on risk percent of margin.

## Description

**Author of the idea** — [Volodymyr Neborachko](/en/users/sky "Volodymyr Neborachko (sky)"), **Author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor opens a deal in the breakout direction — the breakout level should be set manually. It is possible to configure the EA to trade only Buy or only Sell:

![Brakeout_Trader_v1 inputs](https://c.mql5.com/18/280/Brakeout_Trader_v1_inputs__1.png "Brakeout_Trader_v1 inputs")

Breakout is determined based on the Close prices of the first and second bar. Upward breakout condition:

```
//--- Buy
   if(iClose(1)>AppPrice && iClose(2)<=AppPrice)
```

Downward breakout condition:

```
//--- Sell
   if(iClose(1)<AppPrice && iClose(2)>=AppPrice)
```

The Expert Advisor calculates the lot value dynamically depending on the specified risk percent of free margin.
