# 18AvgMA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:28Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22935
- **Fichiers** : `18AvgMA.mq5`

> The "Average of 18 Moving Averages" indicator

## Description

Average of 18 Moving Averages shows the average value of 18 different moving averages.

It has two input parameters:

* **Period** - calculation period of each MA used in calculation
* **Applied price** - price used for the calculation of each MA

Calculation:

MA = (MA1 + MA2 + MA3 + ... + MA18) / 18.0

Moving averages used in the calculation:

1. [Simple](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#sma "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#sma")
2. [Exponential](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#ema "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#ema")
3. [Smoothed](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#smma "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#smma")
4. [Linear-Weighted](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#lwma "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/trend_indicators/moving_average#lwma")
5. [Wilder Exponential](/en/code/21684)
6. [Sine-Weighted](/en/code/22509)
7. [Triangular](/en/code/20437)
8. [Least Square](/en/code/20422)
9. [Hull MA by Alan Hull](/en/code/20418)
10. [Zero-Lag Exponential](/en/code/22439)
11. [Instantaneous Trendline by J.Ehlers](/en/code/20569)
12. [Moving Median](/en/code/19891)
13. [Geometric Mean](/en/code/19954)
14. [Regularized EMA by Chris Satchwell](/en/code/20433)
15. [Integral of Linear Regression Slope](/en/code/20443)
16. Combination of [LSMA](/en/code/20422) and [ILRS](/en/code/20443)
17. [Triangular MA generalized by J.Ehlers](/en/code/23109)
18. [Volume-Weighted](/en/code/20334)

![](https://c.mql5.com/18/289/18AvgMA__1.png)

![](https://c.mql5.com/18/289/18AvgMA1__1.png)
