# Terminator_v2.0

- **Catégorie** : Experts
- **Auteur** : [Dmitry Fedoseev](https://www.mql5.com/en/users/integer)
- **Publié** : 2012-12-05T10:47Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1113
- **Fichiers** : `terminator_v2z0.mq5`

> Intitial position is opened according to signals of the indicator.(there are six variants). If position becomes unprofitable, its volume is increased

## Description

The Expert Advisor is rewritten from MQL4, the author Alejandro Galindo and Tom Maneval, published by [Scriptor](https://www.mql5.com/en/users/scriptor "https://www.mql5.com/en/users/scriptor"), link to the source - [https://www.mql5.com/en/code/7598](/en/code/7598).

**How it works**

The Expert Advisor opens position according to signals taken from different indicators.

Required indicators:

* [Pivot Lines TimeZone](/en/code/1114).
* [Support\_and\_Resistance](/en/code/401).
* [i\_Trend](/en/code/1115).

There are six variants of trade signals:

1. On the indicator [MACD](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/macd "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/macd"). When the indicator grows, it is allowed to buy, when it falls, it is allowed to sell.
2. On the Pivot Lines TimeZone indicator. If price is higher than the Pivot level, a buy is allowed, if it is lower, a sell is allowed.
3. On the Support\_and\_Resistance indicator. When Resistance level is crossed upwards, a buy position opening performs. If Support level is crossed downwards, a sell position is opened.
4. On the i\_Trend and the [RSI](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/rsi "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/rsi") indicators. When green line of the i\_Trend is higher than the red line and raises, RSI raises, then a buy opens. When green line of the i\_Trend is lower than the red line and falls and RSI falls, then a sell opens.
5. On the i\_Trend, RSI and [stochastic](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so") indicators. When green line of the i\_Trend indicator is higher than the red line and raises, the main Stochastic Oscillator is higher than the signal and raises staying between high and low levels, RSI raises, then a buy opens. When green line of the i\_Trend indicator is lower than the red line and falls, the main Stochastic Oscillator is lower than the signal and falls staying between high and low levels, RSI falls, then a sell opens.
6. On the i\_Trend, RSI, stochastic [MFI](https://www.metatrader5.com/en/terminal/help/indicators/volume_indicators/mfi "https://www.metatrader5.com/en/terminal/help/indicators/volume_indicators/mfi") indicators. When green line of the i\_Trend indicator is higher than the red line and raises, the main Stochastic Oscillator is higher than the signal and raises staying between high and low levels, RSI raises, MFI raises, then a buy opens. When green line of the i\_Trend indicator is lower than the red line and falls, the main Stochastic Oscillator is lower than the signal and falls staying between high and low levels, RSI falls, MFI falls, then a sell opens.

Initial position volume is equal to Lots variable or calculated proportionally to ready assets (MaximumRisk variable when Lots=0).

If position becomes unprofitable, its volume is increased. Volume is increased through one Pip step of points from last deal price in case of a trade signal corresponding to position direction.

At first increase of volume is performed by multiplying lot by 2. Then the number of deals with multiplying by 2 is defined by DoubleCount variable, after that multiplying by 1.5. performs.

The total number of single sequence deals is defined by MaxCount variable.

First of all, the position opens with TakeProfit. TakeProfit2 variable is used when volume is increased, Take Profit level is calculated from total position price.

If TakeProfit=0 or TakeProfit2=0 the initial position or a position when volume is increased will be without Take Profit. In this case trailing function (TrailingStop variable) must be used.

The last increase of volume is performed by setting Stop Loss (StopLoss variable), if StopLoss variable value is equal to 0, Stop Loss won't be set.

The results of work of the Expert Advisor are shown in tester.

![](https://c.mql5.com/18/186/TesterGraphReport2012409g19__1.png)

**Parameters**

* Trade\_ON - Open position is allowed.
* Lots - lot; when 0, the MaxrR parameter is used.
* MaximumRisk - Risk (default value Lots=0).
* StopLoss - Stop Loss in points, 0 - without Stop Loss.
* TakeProfit - Take Profit in initial position in points.
* TakeProfit2 - Take Profit in adding in points.
* MaxCount - Maximum number of open positions in one side, if -1 is unlimited.
* DoubleCount - Number of deals with Lot multiplier factor 2, others open with Lot multiplier factor 1.5.
* Pips - Adding level in points.
* Trailing - Trailing stop level; when the value is 0, the trailing stop is disabled.
* Shift - Bar on which indicators are checked: 0 - forming bar, 1 - first formed bar.
* ReverseCondition - Change buy and sell signals.
* OPEN\_POS\_BASED\_ON - Type of trade signals.
* MACD\_FastPeriod - Period of fast МА MACD.
* MACD\_SlowPeriod - Period of slow МА MACD.
* MACD\_Price - MACD price.
* Pivot\_DayStartHour - Hour of day start.
* Pivot\_DayStartMinute - Minutes of day start.
* Pivot\_AttachSundToMond - Attach Sunday bars to Monday.
* SupRes\_iPeriod - Period of the Support\_and\_Resistance indicator.
* iT\_Price - Type of price by which price and Bollinger Bands difference is calculated.
* iT\_BBPeriod - Period of Bollinger Bands (BB).
* iT\_BBShift - Shift of Bollinger Bands (BB).
* iT\_BBDeviation - Deviation of Bollinger Bands (BB).
* iT\_BBPrice - Price of Bollinger Bands (BB).
* iT\_BBLine - Used line of Bollinger Bands.
* iT\_BullsBearsPeriod - Period of Bulls Bears Power.
* RSI\_Period - Period of RSI.
* RSI\_Price - Price of RSI.
* St\_KPeriod - Period of К stochastic.
* St\_DPeriod - Period of D stochastic.
* St\_SPeriod - Period of S stochastic.
* St\_Method - The method of stochastic.
* St\_Price - Price of stochastic.
* St\_UpperLevel - Upper level of stochastic.
* St\_LowerLevel - Lower level of stochastic.
* MFI\_Period - Period of MFI.
* MFI\_Volume - Volume of MFI.
