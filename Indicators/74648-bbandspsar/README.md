# BBandsPsar

- **Catégorie** : Indicators
- **Auteur** : [Daniel Opoku](https://www.mql5.com/en/users/wamek)
- **Publié** : 2026-07-05T13:45Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/74648
- **Fichiers** : `BBandsPsar.mq5`

> BBandsPsar is a custom hybrid indicator that fuses Bollinger Bands volatility framework with the Parabolic SARs trend-following logic. By integrating these two methodologies, it effectively reconciles market volatility with emerging trend dynamics within a single, cohesive tool.

## Description

**BBandsPsar**is a custom hybrid indicator that combines a volatility framework (Bollinger Bands) with a trend-following mechanism (Parabolic SAR) into a single technical tool.

By measuring the distance between the Parabolic SAR value and the candle's open or close, the indicator captures the alternating, trend-switching nature of the SAR. It then scales this gap using Bollinger Bands to plot the resulting values as a standardized histogram. This standardization provides a consistent, cross-asset threshold, making it easy to analyze different financial instruments under a unified scale.

For maximum flexibility, BBandsPsar fully inherits the input parameters of both underlying indicators, allowing traders to fine-tune its sensitivity and behavior.

![Input1](https://c.mql5.com/18/181/Pmt15.png "Input1")

![Demo4](https://c.mql5.com/18/181/Pmt5.png "Demo4")

If you want dynamic input testing for Bollinger bands replace this code :

```
bandsHandle = iBands(_Symbol, _Period, 20, 0, 2, PRICE_CLOSE);
```

with

```
bandsHandle = iBands(_Symbol, _Period, blpd, 0, bldev, PRICE_CLOSE);
```

To allow input variables to be passed dynamically into the **iBands** function
