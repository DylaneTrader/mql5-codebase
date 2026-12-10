# MicroPivots

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T08:59Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23525
- **Fichiers** : `MicroPivots.mq5`

> Indicator Micro Pivots

## Description

Indicator Micro Pivots displays the selected Fibonacci levels between two moving averages.

It has thirty-two adjustable parameters:

* **First MA period** - first moving average calculation period
* **First MA method** - first moving average calculation method
* **First MA applied price** - first moving average calculation price
* **Second MA period** - second moving average calculation period
* **Second MA method** - second moving average calculation method
* **Second MA applied price** - second moving average calculation price
* **Show Fibo-level 1** - show Fibonacci level 1
* **Fibo-level 1 value** - value of Fibonacci level 1
* **Show Fibo-level 2**- show Fibonacci level 2
* **Fibo-level 2 value** - value of Fibonacci level 2
* **Show Fibo-level 3** - show Fibonacci level 3
* **Fibo-level 3 value** - value of Fibonacci level 3
* **Show Fibo-level 4** - show Fibonacci level 4
* **Fibo-level 4 value** - value of Fibonacci level 4
* **Show Fibo-level 5** - show Fibonacci level 5
* **Fibo-level 5 value** - value of Fibonacci level 5
* **Show Fibo-level 6** - show Fibonacci level 6
* **Fibo-level 6 value** - value of Fibonacci level 6
* **Show Fibo-level 7** - show Fibonacci level 7
* **Fibo-level 7 value** - value of Fibonacci level 7
* **Show Fibo-level 8** - show Fibonacci level 8
* **Fibo-level 8 value** - value of Fibonacci level 8
* **Show Fibo-level 9** - show Fibonacci level 9
* **Fibo-level 9 value** - value of Fibonacci level 9
* **Show Fibo-level 10** - show Fibonacci level 10
* **Fibo-level 10 value** - value of Fibonacci level 10
* **Show Fibo-level 11** - show Fibonacci level 11
* **Fibo-level 11 value** - value of Fibonacci level 11
* **Show Fibo-level 12** - show Fibonacci level 12
* **Fibo-level 12 value** - value of Fibonacci level 12
* **Show Fibo-level 13** - show Fibonacci level 13
* **Fibo-level 13 value** - value of Fibonacci level 13

Types of moving averages that can be used as the calculation method:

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

![](https://c.mql5.com/18/291/MicroPivots__1.png)

![](https://c.mql5.com/18/291/MicroPivots0__1.png)
