# Billy expert

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T09:53Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19467
- **Fichiers** : `Billy_expert.mq5`

> A trading strategy "three bars down, Stochastic up".

## Description

**Author of the idea**: [Boris](/en/users/bobbybo "Boris (bobbybo)"), **author of the mq5 code**: [barabashkakvn](/en/users/barabashkakvn).

The main idea of ​​the trading strategy is as follows: when there are three down bars on the current timeframe:

![Billy expert three candles](https://c.mql5.com/18/282/Billy_expert_three_candles__1.png "Billy expert three candles")

and the main Stochastic line is above the signal line on the other two timeframes:

![Billy expert stochastic](https://c.mql5.com/18/282/Billy_expert_stochastic__1.png "Billy expert stochastic")

a Buy signal emerges.

The strategy handles only Buy signals.

Testing in the M15 timeframe:

![Billy expert EURUSD M15](https://c.mql5.com/18/282/Billy_expert_EURUSD_M15__1.png "Billy expert EURUSD M15")

![Billy expert GBPUSD M15](https://c.mql5.com/18/282/Billy_expert_GBPUSD_M15__1.png "Billy expert GBPUSD M15")

![Billy expert USDJPY M15](https://c.mql5.com/18/282/Billy_expert_USDJPY_M15__1.png "Billy expert USDJPY M15")

### Input Parameters

* **Lots** - position volume;
* **Stop Loss**
* **Take Profit**
* **Max positions** - the maximum number of open positions;
* **timeframe Stochastic #1** - timeframe for Stochastic #1;
* **timeframe Stochastic #2** - timeframe for Stochastic #2;
* **magic number** - Expert Advisor identifier.
