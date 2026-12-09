# Ehlers Quotient Transform

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-05-01T16:52Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/34612
- **Fichiers** : `Ehlers_Quotient_Transform.mq5`

> Ehler´s Quotient Transform

## Description

From one of the posts of the forum it turned out that there is no "pure metatrader 5" version of this indicator. Some of the Ehlers explanation (the rest in the original TASC  V32.8 article ) :

**John Ehlers:**  

Early Trend Detection  
  
Here’s one way to detect a trend early and know how long to stick with it.  
  
Trading the trend is a favorite technique of technical analysts. Trends are usually detected by some variation of following a moving average. The problem with this approach is that the moving averages invariably introduce lag because they require a relatively large amount of historical data to form a reliable indicator. This article introduces the quotient transform, which nonlinearly manipulates indicators to not only produce an early trend detection but also provides the ability to know how long to stick with the trend.  
  
QUOTIENT TRANSFORM MATHEMATICS  
  
Transforms are handy devices that change indicator waveforms to better interpret the meaning of various indicators. They introduce zero lag into the indicators, which is a good thing. For example, a Fisher transform changes any indicator probability distribution to have a nearly normal probability distribution, with the result that visibility peak turning points are highly amplified.

...

So here it is

![](https://c.mql5.com/18/294/Capture_cb__11.png)

[![](https://c.mql5.com/18/294/capture__23.png)](https://c.mql5.com/18/294/capture__22.png "https://c.mql5.com/18/97/capture__2.png")
