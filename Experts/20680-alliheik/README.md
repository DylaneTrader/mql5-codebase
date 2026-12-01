# AlliHeik

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:56Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20680
- **Fichiers** : `AlliHeik.mq5`, `Heiken_ashi_smoothed_oscillator.mq5`

> Trading on indicator Heiken Ashi Smoothed Oscillator. Settings for placing Stop Loss, Take Profit, and Trailing the positions.

## Description

**Idea by**: [josef strauss](/en/users/joforex "josef strauss (joforex)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA uses indicator [Heiken Ashi Smoothed Oscillator](/en/code/20535 "Heiken Ashi Smoothed Oscillator - indicator for MetaTrader 5"):

![](https://c.mql5.com/18/284/cb-1__112.png)

Exemplary signals "Open Buy" and "Open Sell":

![AlliHeik signal Buy](https://c.mql5.com/18/284/AlliHeik_signal_Buy__1.png "AlliHeik signal Buy")

![AlliHeik signal Sell](https://c.mql5.com/18/284/AlliHeik_signal_Sell__1.png "AlliHeik signal Sell")

Signals for opening positions is only received when a new bar appears, while trailing the positions is checked at each tick.

In this EA, the entire code relating to defining input parameters for Moving Average, to creating an indicator, and to receiving the indicator values is provided with comments - I decided not to completely remove this code: Perhaps, somebody would find a solution for applying it.

Instead, the following parameters were added: Trailing, signal reverse, and closing the opposite position when a signal appears.

### Trailing

Position trailing. When the **Trailing Stop** is set to zero, trailing will be disabled.

### Reverse

Flag **Reverse signal** completely turns the value of the signal for opening a position.

### Closing the opposite position when a signal appears

Flag **Close the opposite position on a signal** at the value of **true**:

1. It allows opening SEVERAL positions;
2. When the "Open Buy" signal is received, it will close Sell positions; when the "Open Sell" signal is received, it will close Buy positions.

At the value of **false**, the EA will have ONLY ONE position in the market and, therefore, will not close the opposite position.

### Recommendations on Optimization

Exemplary parameters, such as initial value, step, and final value, for symbols on H1:

![AlliHeik optimization](https://c.mql5.com/18/284/AlliHeik_optimization__1.png "AlliHeik optimization")
