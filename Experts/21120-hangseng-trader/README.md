# Hangseng Trader

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-07-13T15:10Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21120
- **Fichiers** : `Hangseng_Trader.mq5`

> A trading system based on object Fibonacci Lines (OBJ_FIBO) and on indicator Resistance & Support

## Description

**Idea by**: [Risdyanto Risdyanto](/en/users/aristrader "Risdyanto Risdyanto (aristrader)").

**MQL5 code by**: [barabashkakvn](/en/users/barabashkakvn).

Indicator [Resistance & Support](/en/code/19241) is used:

![Resistance & Support](https://c.mql5.com/18/285/Resistance_i_Support__1.png "Resistance & Support")

The Expert Advisor works in two timeframes: Indicator Resistance & Support is constructed on the current timeframe, while object Fibonacci Lines (OBJ\_FIBO) is based on the High and Low of the daily timeframe, and parameter "**Number of DAUY bars for finding support and resistance levels**" is equal to "***1***":

![Hangseng Trader](https://c.mql5.com/18/285/Hangseng_Trader__1.png "Hangseng Trader")

Inputs

* Lots - position volume
* Trailing Stop (in pips) - trailing
* Trailing Step (in pips) - trailing step
* Number of DAUY bars for finding support and resistance levels - amount of days for calculating Fibo
* MA: averaging period - Moving Average averaging period
* MA: horizontal shift - horizontal Moving Average shift
* MA: smoothing type - Moving Average smoothing type
* MA: type of price - price type used as the basis for calculating the Moving Average indicator
* magic number - the unique EA identifier

Exemplary testing on EURUSD,M15:

![Hangseng Trader Test](https://c.mql5.com/18/285/Hangseng_Trader_Test__1.png "Hangseng Trader Test")
