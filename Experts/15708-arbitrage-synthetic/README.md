# Arbitrage Synthetic

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-03-01T09:20Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15708
- **Fichiers** : `ArbSint.mq5`

> A trading robot for performing arbitrage between EURGBP and its synthetic quotes (triangular arbitrage).

## Description

An example of an Expert Advisor, which compares EURGBP to a synthetic equivalent and trades in the direction of a delay in quotes following an original logic (one-leg arbitrage). The delay is calculated for each currency pair: EURGBP, EURUSD, GBPUSD.

```
input int spread=35;     // Spread deviations in points (between synthetic and base pair)
```

A deviation in points from a synthetic equivalent and the minimum time lag (how long the deviation lasts) are set for each pair.

Now brokers offer high-quality and fast quoting, therefore this simple arbitrage has low (or zero) efficiency in real conditions. However, the original strategy can be used as an example to create your own strategies.

Testing should be performed on **real ticks**. Check the screenshot for the example of settings.

![](https://c.mql5.com/18/277/snip_20180102161014__1.png)
