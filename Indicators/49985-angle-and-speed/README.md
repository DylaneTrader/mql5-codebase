# Angle and Speed

- **Catégorie** : Indicators
- **Auteur** : [Aleksandr Slavskii](https://www.mql5.com/en/users/s22aa)
- **Publié** : 2025-04-04T10:54Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/49985
- **Fichiers** : `AnglelSpeed.mq5`

> The indicator shows the angle or average speed of price change.

## Description

Inspired by the [message](/ru/forum/160683/page2401#comment_53296507)

![Angle](https://c.mql5.com/18/158/Angle.png "Angle")

The indicator calculates the angle between the trend line and the horizontal. On the X axis - minute bars are taken, regardless of the timeframe, on the Y axis - points.

[![м1](https://c.mql5.com/18/158/61.png "м1")](https://c.mql5.com/18/158/71.png "https://c.mql5.com/18/155/71.png")

Please note that local minima or maxima on the lower timeframes may not coincide with the beginning of the bar on the higher TFs.

Because of this, the indicator values may not differ significantly on different TFs.

The second variant of the indicator calculates the average rate of price change - pips/minute.

[![м1+](https://c.mql5.com/18/158/h1v.png "м1+")](https://c.mql5.com/18/158/01x.png "https://c.mql5.com/18/155/01x.png")

How to use this indicator? I don't know. Imho, absolutely useless thing.

I added a basement. However, the same useless.

[![cellar](https://c.mql5.com/18/158/Image_4__1.png "cellar")](https://c.mql5.com/18/158/Image_4.png "https://c.mql5.com/18/155/Image_4.png")
