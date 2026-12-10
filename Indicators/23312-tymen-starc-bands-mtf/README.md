# Tymen_STARC_Bands_MTF

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:26Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23312
- **Fichiers** : `Tymen_STARCBands_MTF.mq5`

> The Multi timeframe Tymen STARC Bands indicator

## Description

Multi timeframe Tymen STARC Bands is a multi-timeframe version of the [Tymen STARC Bands](/en/code/23313) indicator. Shows three [Tymen STARC Bands](/en/code/23313) indicators with different parameters and timeframes on the current chart.

It has twenty six input parameters:

* **Drawing mode** - indicator drawing type

+ **Steps** - as a ladder
+ **Slope** - sloping lines

* **Show middle lines** - show middle lines of Tymen STARC Bands
* **Show first Tymen STARC Bands** - draw the first Tymen STARC Bands indicator
* **First bands timeframe** - timeframe the first Tymen STARC Bands indicator
* **First bands ATR period** - ATR calculation period for the first Tymen STARC Bands
* **First bands MA period** - MA calculation period for the first Tymen STARC Bands
* **First bands Method** - MA type of the first Tymen STARC Bands
* **First bands Applied price** - MA calculation price of the first Tymen STARC Bands
* **First bands ATR coefficient** - external ATR period of the first Tymen STARC Bands
* **First bands ATR middle coefficient** - internal ATR period of the first Tymen STARC Bands
* **Show second Tymen STARC Bands** - draw the second Tymen STARC Bands indicator
* **Second bands timeframe** - timeframe the second Tymen STARC Bands indicator
* **Second bands ATR period** - ATR calculation period for the second Tymen STARC Bands
* **Second bands MA period** - MA calculation period for the second Tymen STARC Bands
* **Second bands Method** - MA type of the second Tymen STARC Bands
* **Second bands Applied price** - MA calculation price of the second Tymen STARC Bands
* **Second bands ATR coefficient** - external ATR period of the second Tymen STARC Bands
* **Second bands ATR middle coefficient** - internal ATR period of the second Tymen STARC Bands
* **Show third Tymen STARC Bands** - draw the third Tymen STARC Bands indicator
* **Third bands timeframe** - timeframe the third Tymen STARC Bands indicator
* **Third bands ATR period** - ATR calculation period for the third Tymen STARC Bands
* **Third bands MA period**- MA calculation period for the third Tymen STARC Bands
* **Third bands Method** - MA type of the third Tymen STARC Bands
* **Third bands Applied price** - MA calculation price of the third Tymen STARC Bands
* **Third bands ATR coefficient** - external ATR period of the third Tymen STARC Bands
* **Third bands ATR middle coefficient** - internal ATR period of the third Tymen STARC Bands

The types of Moving Averages, which can be used for each of the three Tymen STARC Bands:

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

![](https://c.mql5.com/18/290/Tymen_STARC_Bands_MTF_step__1.png)

Fig.1. Multi timeframe Tymen STARC Bands, H4, H12 and D1 data on the H1 chart, Drawing mode = Steps

![](https://c.mql5.com/18/290/Tymen_STARC_Bands_MTF_slope__1.png)

Fig.2. Multi timeframe Tymen STARC Bands, H4, H12 and D1 data on the H1 chart, Drawing mode = Slope
