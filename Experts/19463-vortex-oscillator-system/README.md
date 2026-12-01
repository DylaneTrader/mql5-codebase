# Vortex Oscillator System

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T09:52Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19463
- **Fichiers** : `Vortex_Oscillator_System.mq5`

> A trading system based on the Vortex Oscillator signals.

## Description

**The author of the idea**: [Neil](/en/users/scratchman "Neil (scratchman)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

A trading system based on the [Vortex Oscillator](/en/code/19460 "Vortex Oscillator - indicator for MetaTrader 5") signals.

Attention! In order to provide conditions for the EA operation, you should add the compiled [Vortex Oscillator](/en/code/19126 "Vortex - indicator for MetaTrader 5") file to [data folder]\MQL5\Indicators

A Note from the Author:

Vortex Oscillator is an Expert Advisor based on the Vortex Oscillator indicator, which is constructed as a difference between VI+ and VI- lines of the [Vortex](/en/code/19126 "Vortex - indicator for MetaTrader 5") indicator. It is drawn as a histogram oscillating around the zero line.

The system contains some properties which are not available in [Vortex Indicator System](/en/code/19137 "Vortex Indicator System - Expert Advisor for MetaTrader 5"). If you turn off all parameters, it will be a simple reversal trading system, which closes long positions upon sell signals and opens short ones, and vice versa.

Parameters include the values of Stop Loss and Take Profit used for long and short positions respectively. A separate threshold parameter enables counting of Vortex Oscillator signals. When parameters are enabled, the system closes positions and does not open new ones until new trading signals appear.

I have tested the code and I'm sure it works as intended. Nevertheless, this Expert Advisor does not pretend to be profitable. It is only a basis for further studies of the Vortex indicator as a trading tool. My preliminary tests showed that the EA **is not profitable** in its current form.

**DISCLAIMER**: The Expert Advisor is provided "as is". The author does not guarantee that the EA will be effective in real trading. The EA is only given for educational purposes. Do not use it on real accounts until you adjust it to for your trading style and risk management.

Backtest results on USDJPY:

![Vortex Oscillator System test](https://c.mql5.com/18/282/Vortex_Oscillator_System_test__1.png "Vortex Oscillator System test")

The following parameters were obtained:

![Vortex Oscillator System parameters](https://c.mql5.com/18/282/Vortex_Oscillator_System_parameters__1.png "Vortex Oscillator System parameters")
