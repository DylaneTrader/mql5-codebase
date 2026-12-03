# OzFx

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-11-03T12:21Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18827
- **Fichiers** : `OzFx.mq5`

> The OzFx system. It uses Accelerator Oscillator and Stochastic Oscillator.

## Description

**Author of the idea**:  [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)"), **mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

Description of generation of position open signals:

* Stoh\_main\_1 - the value of Stochastic Oscillator on bar #1.
* InpStochasticLevel - input for Stochastic level.
* AC\_1 - the value of Accelerator Oscillator on bar #1.
* ACPrev\_2 - the value of Accelerator Oscillator on bar #2.

BUY signal - when Stochastic Oscillator on bar #1 is greater than the Stochastic level input and Accelerator Oscillator on bar #1 is greater than Accelerator Oscillator on bar #2. In this case, Accelerator Oscillator on bar #1 should be above zero, and Accelerator Oscillator on #2 should be below zero:

```
if(Stoh_main_1>InpStochasticLevel && AC_1>ACPrev_2 && AC_1>0 && ACPrev_2<0 && count_buys==0)
...
```

SELL signal - when Stochastic Oscillator on bar #1 is less than the Stochastic level input and Accelerator Oscillator on bar #1 is less than Accelerator Oscillator on bar #2. In this case, Accelerator Oscillator on bar #1 should be below zero, and Accelerator Oscillator on #2 should be above zero:

```
if(Stoh_main_1<InpStochasticLevel && AC_1<ACPrev_2 && AC_1<0 && ACPrev_2>0 && count_sells==0)
...
```

An example of a SELL signal:

![OzFx signal SELL](https://c.mql5.com/18/281/OzFx_signal_SELL__1.png "OzFx signal SELL")

When a signal is received, we open five positions with the same lot. The first position has Stop Loss and Take Profit equal to zero. All subsequent positions have equal Stop Loss and each one has an increasing Take Profit with the step of the input **Take Profit (in pips)**.

Testing results on all symbols on PERIOD\_D1:

![OzFx optimization results](https://c.mql5.com/18/281/OzFx_optimization_results__2.png "OzFx optimization results")
