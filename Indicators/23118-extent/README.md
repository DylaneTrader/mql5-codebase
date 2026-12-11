# Extent

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-11-20T12:44Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23118
- **Fichiers** : `Extent.mq5`

> Extent indicator

## Description

Extent oscillator displays the difference between the moving average and the price as a colored histogram.

It has four inputs:

* **MA period** - moving average calculation period
* **MA type** - moving average type

+ **Simple** - [simple moving average](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#sma "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#sma")
+ **Exponential** - [exponential moving average](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#ema "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#ema")
+ **Smoothed** - [smoothed moving average](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#smma "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#smma")
+ **Linear-Weighted** - [linear weighted moving average](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#lwma "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#lwma")
+ **Wilder Exponential** - [Welles Wilder's exponential moving average](/en/code/21684)
+ **Sine-Weighted** - [sine-weighted moving average](/en/code/22509)
+ **Triangular** - [triangular moving average](/en/code/20437)
+ **Least Square** - [least square moving average (LSMA)](/en/code/20422)
+ **Hull MA by Alan Hull** - [Hull's moving average (HMA)](/en/code/20418)
+ **Zero-Lag Exponential** - [exponential moving average with the minimum delay](/en/code/22439)
+ **Instantaneous Trendline by J.Ehlers** - [John Ehlers' trendline](/en/code/20569)
+ **Moving Median** - [moving median](/en/code/19891)
+ **Geometric Mean** - [moving average based on the geometric mean method](/en/code/19954)
+ **Regularized EMA by Chris Satchwell** - [moving average based on Chris Satchwell's Regularized EMA method](/en/code/20433)
+ **Integral of Linear Regression Slope** - [integral of linear regression slope (ILRS MA)](/en/code/20443)
+ **Combination of LSMA and ILRS** - moving average - combination of [LSMA](/en/code/20422) and [ILRS](/en/code/20443) methods
+ **Triangular MA generalized by J.Ehlers** - [John Ehlers' triangular moving average](/en/code/23109)
+ **Volume-Weighted** - [volume-weighted moving average](/en/code/20334)

* **MA applied price** - moving average calculation price
* **Price for comparison** - compared price

![](https://c.mql5.com/18/290/Extent__1.png)
