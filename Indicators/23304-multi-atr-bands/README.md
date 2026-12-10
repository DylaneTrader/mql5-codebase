# Multi_ATR_Bands

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:42Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23304
- **Fichiers** : `Multi_ATR_Bands.mq5`

> Three ATR Bands with multiple selection

## Description

'Three ATR Bands with multiple selection' indicator is a set of three ATR Bands indicators each having adjustable parameters.

It has nineteen input parameters:

* **Show middle lines** - show the middle ATR Band (Yes/No)
* **Show first ATR Bands** - show the first ATR Bands indicator (Yes/No)
* **First ATR period** - ATR calculation period for the first ATR Bands
* **First MA period** - MA calculation period for the first ATR Bands (middle line)
* **First MA type** - MA type for the first ATR Bands
* **First applied price** - MA calculation price for the first ATR Bands
* **First bands multiplier** - ATR multiplier for the first ATR Bands
* **Show second ATR Bands** - show the second ATR Bands indicator (Yes/No)
* **Second ATR period** - ATR calculation period for the second ATR Bands
* **Second MA period** - MA calculation period for the second ATR Bands (middle line)
* **Second MA type** - MA type for the second ATR Bands
* **Second applied price** - MA calculation price for the second ATR Bands
* **Second bands multiplier** - ATR multiplier for the second ATR Bands
* **Show third ATR Bands** - show the third ATR Bands indicator (Yes/No)
* **Third ATR period** - ATR calculation period for the third ATR Bands
* **Third MA period** - MA calculation period for the third ATR Bands (middle line)
* **Third MA type** - MA type for the third ATR Bands
* **Third applied price** - MA calculation price for the third ATR Bands
* **Third bands multiplier** - ATR multiplier for the third ATR Bands

The types of Moving Averages, which can be used for each of the three ATR Bands:

* **Simple** - [simple moving average](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#sma "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#sma")
* **Exponential** - [exponential moving average](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#ema "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#ema")
* **Smoothed** - [smoothed moving average](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#smma "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#smma")
* **Linear-Weighted** - [linear weighted moving average](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#lwma "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#lwma")
* **Wilder Exponential** - [Welles Wilder's exponential moving average](/en/code/21684)
* **Sine-Weighted** - [sine-weighted moving average](/en/code/22509)
* **Triangular** - [triangular moving average](/en/code/20437)
* **Least Square** - [least square moving average (LSMA)](/en/code/20422)
* **Hull MA by Alan Hull** - [Hull's moving average (HMA)](/en/code/20418)
* **Zero-Lag Exponential** - [exponential moving average with the minimum delay](/en/code/22439)
* **Instantaneous Trendline by J.Ehlers** - [John Ehlers' trendline](/en/code/20569)
* **Moving Median** - [moving median](/en/code/19891)
* **Geometric Mean** - [moving average based on the geometric mean method](/en/code/19954)
* **Regularized EMA by Chris Satchwell** - [moving average based on Chris Satchwell's Regularized EMA method](/en/code/20433)
* **Integral of Linear Regression Slope** - [integral of linear regression slope (ILRS MA)](/en/code/20443)
* **Combination of LSMA and ILRS** - moving average - combination of [LSMA](/en/code/20422) and [ILRS](/en/code/20443) methods
* **Triangular MA generalized by J.Ehlers** - [John Ehlers' triangular moving average](/en/code/23109)
* **Volume-Weighted** - [volume-weighted moving average](/en/code/20334)

Calculation:

Top = Middle + ATR \* Multiplier

Bottom = Middle - ATR \* Multiplier

Middle = MA(Applied price, MA period, MA type)

Since the indicator provides wide options for adjusting the indicator lines, it is convenient for trading at rollbacks from extreme values.

![](https://c.mql5.com/18/290/Multi_ATR_Bands__1.png)
