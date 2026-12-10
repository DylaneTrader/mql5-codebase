# Fibo_Average2

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:29Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23107
- **Fichiers** : `Fibo_Average2.mq5`

> The Fibo Average2 indicator

## Description

Fibo Average2 is the second version of the [Fibo average](/en/code/21406) indicator. It shows the moving average, which is calculated using bar prices with a shift from the current one by Fibo numbers. In addition, it also displays the second moving average calculated by data of the first Fibo MA using any of the eighteen MA calculation methods.

There are four input parameters:

* **MA period** - averaging МА calculation period
* **MA method** - averaging МА calculation method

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

* **FiboMA applied price**
* **Fibo count** - number of Fibo numbers for calculating FiboMA

Sample calculation:

if the number of Fibo numbers (FiboCount) = 8, then

FiboMA = (Price[i] + Price[i+1] + Price[i+1] + Price[i+2] + Price[i+3] + Price[i+5] + Price[i+8] + Price[i+13]) / FiboCount

MA = MA(FiboMA, Period, Method)

where:

Price = FiboMA applied price

![](https://c.mql5.com/18/290/Fibo_Average2__1.png)
