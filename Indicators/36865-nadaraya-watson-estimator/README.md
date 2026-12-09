# Nadaraya-Watson estimator

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-10-20T17:37Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/36865
- **Fichiers** : `Nadaraya-Watson_estimator.mq5`

> Nadaraya-Watson estimator

## Description

Nadaraya and Watson, both in 1964, proposed to estimate values as a locally weighted average, using a kernel as a weighting function

It is producing a non-causal (re-calculating) smoothed value that then can be used as an estimate of a possible trend for future values. No extrapolation added to this indicator (in order to avoid fuss that shall inevitably happen when people start using it, as they should not, as signals). The indicator is based on luxAlgo work for different trading platform

![](https://c.mql5.com/18/295/Capture_cb__1.png)

[![](https://c.mql5.com/18/295/Capture__3.png)](https://c.mql5.com/18/295/Capture__2.png "https://c.mql5.com/18/100/Capture.png")

**Recommendations:**

* Use it for discretional estimates only
* never use it in any signaling mode
