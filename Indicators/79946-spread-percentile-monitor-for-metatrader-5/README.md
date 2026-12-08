# Spread Percentile Monitor for MetaTrader 5

- **Catégorie** : Indicators
- **Auteur** : [Joseph Sunday](https://www.mql5.com/en/users/sunjoe890)
- **Publié** : 2026-12-07T18:36Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79946
- **Fichiers** : `spreadpercentilemonitor.mq5`

> A lightweight indicator that measures the current spread relative to recent historical spreads and displays the result as a percentile ranking.

## Description

### test on mt5Introduction

Spread is one of the most important trading costs in the foreign exchange market. Although traders frequently monitor the current spread value, the number itself often provides little context. A spread of 15 points may be expensive for one symbol and normal for another.

Spread Percentile Monitor was designed to solve this problem by comparing the current spread against recent historical spread observations. Instead of displaying only the current spread, the indicator calculates a percentile ranking that indicates whether current trading costs are relatively low, normal, or expensive.

### How the Indicator Works

The indicator continuously records spread observations and stores them in a rolling historical window.

Whenever a new spread observation becomes available, the indicator compares the current value against the stored history and calculates a percentile rank.

This percentile rank provides context that is not available from the raw spread value alone. Instead of simply displaying the current spread, the indicator evaluates how expensive or inexpensive the current spread is relative to recent market conditions.

* A percentile of 20% means the current spread is lower than most recent observations.
* A percentile of 50% means the current spread is close to the historical average.
* A percentile of 90% means the current spread is higher than most recent observations.

 

This approach allows traders to evaluate trading costs relative to recent market conditions rather than relying solely on the absolute spread value.

### Status Classification

The indicator classifies spread conditions into three categories.

* LOW COST - spread percentile below 40%.
* NORMAL - spread percentile between 40% and 70%.
* EXPENSIVE - spread percentile above 70%.

Color coding is used to improve readability and provide immediate visual feedback.

### Input Parameters

InpSpreadWindow

Number of historical spread observations used to calculate the percentile ranking.

Larger values provide a smoother percentile estimate, while smaller values respond more quickly to changing market conditions.

### Recommended Usage

Spread Percentile Monitor can be used in several situations where transaction costs matter.

The indicator is particularly useful for traders who want additional context before entering positions and for developers who want to study spread behavior during different market conditions.

* Before opening new positions.
* During low-liquidity market conditions.
* During news events.
* As an educational tool for understanding transaction costs.
* In Strategy Tester visualization mode.

### Conclusion

Spread Percentile Monitor provides a simple and intuitive method for evaluating current spread conditions.

By converting raw spread values into percentile rankings, traders gain context that is not available from the spread value alone. This additional information can help traders better understand execution costs and make more informed trading decisions.
