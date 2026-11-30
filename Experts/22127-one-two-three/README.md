# One Two Three

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T18:39Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22127
- **Fichiers** : `One_Two_Three.mq5`

> The trading system defines flat/trend using iChaikin (Chaikin Oscillator, CHO) indicator.

## Description

**The author of the idea** - [Martes](/en/users/martes "Martes (Martes)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA applies iChaikin (Chaikin Oscillator, CHO) indicator to define the market state: flat or trend.

Positions are opened only when a new bar appears (and only if there is an open signal), trailing works at each tick (the opportunity to move a stop loss level is checked at each tick).

**Flat definition principle**

The EA takes **CHO: Number bars for flat** bars and checks the condition: Chaikin Oscillator value should be within the range from **"-"  CHO: Flat level** to **"+" CHO: Flat level** on all used bars. Valid accuracy - **Channels Flat or Open**. Suppose that **Channels Flat or Open** is equal to 90%. If out of all bars, 90% or more are within the range from **"-"  CHO: Flat level** to **"+" CHO: Flat level**, there is a flat.

![One Two Three flat](https://c.mql5.com/18/287/One_Two_Three_flat__1.png "One Two Three flat")

Now, what should we do with all that data?

In case of a flat, we simply wait for a new bar's arrival. Otherwise, check Chaikin Oscillator value on bar #0:

* if Chaikin Oscillator on bar #0 >= **CHO: Open level** => BUY open signal
* if Chaikin Oscillator on bar #0 <= **- CHO: Open level** => SELL open signal

For EURUSD M5, the default values are written. The test result:

![One Two Three test](https://c.mql5.com/18/287/One_Two_Three_test__1.png "One Two Three test")
