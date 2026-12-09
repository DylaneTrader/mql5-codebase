# SmoothStep

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2022-04-24T19:30Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39118
- **Fichiers** : `SmoothStep.mq5`

> SmoothStep

## Description

In many cases (computer graphics, machine learning, ta analysis) we need normalized values. Smooth step is one of the possible ways to do it

It belongs to the family of sigmoidal (clamping in this case, since this indicator, as is, is not used for interpolation) functions, and is producing a sub-set of what is the built in stochastic, except that I kept it in its original range of 0 to 1 and that it filters out some values that stochastic produces. Also, this indicator can use all the usual prices (not just the close/close or low/high/close)

![](https://c.mql5.com/18/295/Capture_cb__64.png)

[![](https://c.mql5.com/18/295/Capture__137.png)](https://c.mql5.com/18/295/Capture__136.png "https://c.mql5.com/18/104/Capture.png")

**Recommendations:**

* You can use it the same way as stochastic built in indicator
