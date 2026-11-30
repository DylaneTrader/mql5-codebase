# OHLC Stochastic

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T18:25Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22274
- **Fichiers** : `OHLC_Stochastic.mq5`

> The Expert Advisor based on iStochastic (Stochastic Oscillator) indicator and OHLC analysis

## Description

**The author of the idea** - [Ilnaz](/en/users/zan "Ilnaz (zan)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA performs operation inside a bar (on every tick). The EA opens only one position at a time, therefore it is able to work both on hedging and netting accounts. Trailing is applied to a position - during the first modification, the position is moved to a guaranteed breakeven.

**Trading signals**

SELL open signal (if there is an open BUY position, close BUY and open SELL at once)

* main Stochastic line on bar #0 (the value of **87.44** in the figure) is below the Stochastic signal line on bar #0  (the value of **91.78** in the image)
* at least one of the Stochastic lines is above **STO level UP**(the value of **80.00** in the figure)

![OHLC Stochastic signal open sell](https://c.mql5.com/18/288/OHLC_Stochastic_signal_open_sell__1.png "OHLC Stochastic signal open sell")

For BUY, signals are opposite to SELL.

EURUSD, H12, "Every tick based on real ticks" mode:

![OHLC Stochastic test](https://c.mql5.com/18/288/OHLC_Stochastic_test__1.png "OHLC Stochastic test")
