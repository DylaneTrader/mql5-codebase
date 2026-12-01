# Arttrader_v1_5

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-08-23T11:23Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21387
- **Fichiers** : `Arttrader_v1_5.mq5`

> The EA is based on iMA (Moving Average, MA) indicator and analyzes the last six bars.

## Description

**The author of the idea:** Scriptor.

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn).

The EA uses the iMA indicator (Moving Average, MA) and analyzes the last six bars.

Inputs

* How many lots to deal with (may be less than one)
* The period for the averager
* Check for too-big candlesticks (avoid them)
* Check for pairs of big candlesticks
* A smart stop-loss
* The trade's stop loss in case of program error
* The trade's take profit
* The minimum EMA slope to enter a trade
* The maximum EMA slope to enter a trade
* Wait this long to determine candlestick lows/highs (BEGIN)
* Wait this long to determine candlestick lows/highs (END)
* An allowance between the close and low/high price (BEGIN)
* An allowance between the close and low/high price (END)
* If the previous volume is not above this, exit the trade
* A strange but functional imaginary spread adjustment
* magic number

Test for EURUSD H1:

![Arttrader_v1_5](https://c.mql5.com/18/286/Arttrader_v1_5__1.png "Arttrader_v1_5")
