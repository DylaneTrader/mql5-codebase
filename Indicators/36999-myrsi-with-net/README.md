# MyRsi with NET

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-11-02T17:28Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/36999
- **Fichiers** : `MyRsi_with_NET.mq5`

> MyRsi with Noise Elimination Technology - by John Ehlers

## Description

In December 2020 issue of TASC, John Ehlers published an indicator called MyRsi with NET (MyRsi with Noise Elimination Technology) in which he uses a sort of Kendall (auto)correlation to filter out signals

The only deviation in this version is that we can use desired prices (instead of using fixed close price)

![](https://c.mql5.com/18/295/Capture_cb__14.png)

[![](https://c.mql5.com/18/295/Capture__29.png)](https://c.mql5.com/18/295/Capture__28.png "https://c.mql5.com/18/100/Capture__14.png")

**Recommendations:**

* you can use it as any other rsi
* you can combine the signals from rsi and net line (from visual inspection, it seems that net line tends to produce faster and cleaner signals)
