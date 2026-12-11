# Better Volume

- **Catégorie** : Indicators
- **Auteur** : [Flavio Javier Jarabeck](https://www.mql5.com/en/users/fjarabeck)
- **Publié** : 2018-12-02T23:25Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23479
- **Fichiers** : `Minions_BetterVolume.mq5`

> Easy and visual way to check abnormal changes in Volume.

## Description

Every person who studied Technical Analysis knows that one of the drivers of Price Change is Volume. Several training courses show the monitoring of Volume changes using a Moving Average within the Volume indicator in order to let the trader identify changes in its behavior. Since the trader have to visually follow every aspect of his/her trade, it is very easy for him/her to miss a breakout of the Volume Average at that moment.

The proposal of this indicator is to present the volume data BELOW the average set by the trader in very pale colors. When a breakout of this average is happening, the bar in the histogram becomes All Color, presenting a GREEN color for an UPTREND, and a RED color for a DOWNTREND...

Please note that this behavior is NOT necessarily always true, because we can have situations - e.g.: following the information in Tape reading - where the volume is theoretically in an Uptrend but is being absorbed by the SELL side, ending in a Downtrend...

That said, and along with your Trading System, I hope that this indicator be helpful for those trading manually...

| The 2 parameters you need to inform are:    1. The VOLUME TYPE you want to use:  Real Volume, or Tick Volume 2. How many Bars from the past you want to analize as the AVERAGE to be used as a threshold. |
| --- |

[![Better Volume Indicator](https://c.mql5.com/18/290/Annotation_2018-12-02_201710__3.jpg "Better Volume Indicator")](https://c.mql5.com/18/290/Annotation_2018-12-02_201710__2.jpg "https://c.mql5.com/18/78/Annotation_2018-12-02_201710.jpg")

Live Long and Prosper...
