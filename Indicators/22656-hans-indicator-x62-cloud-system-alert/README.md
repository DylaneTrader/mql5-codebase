# Hans_Indicator_x62_Cloud_System_Alert

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T13:12Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22656
- **Fichiers** : `Hans_Indicator_x62_Cloud_System_Alert.mq5`

> An indicator of expanding time zone ranges with the background color filling and the midline of the Hans_Indicator range, capable of giving alerts and sending mail and Push messages at the time of breaking through the expanding of the range formed, with the number of price levels increased up to thirty-one

## Description

An indicator of expanding time zone ranges with the background color filling and the midline of the [Hans\_Indicator](/en/code/22012) range, capable of giving alerts and sending mail and Push messages at the time of breaking through the expanding of the range formed, with the number of price levels increased up to thirty-one. An input parameter has been added, which allows shifting the price grid from the channel center at the larger price changes of an asset.

```
input uint  Slip=0;             // Shifting the coordinate grid vertically by PipsForEntryStep from the middle of the channel
```

At the first start of the indicator, only the visual display of the following parameters is available on the ***Colors*** tab in its settings: Background filling of channels, six upper and six lower levels, and the midline and candles in the end of the list. Parameters of levels seven through thirty-two are set automatically, based on the settings of the preceding levels. 

![Fig.1. Indicator Hans_Indicator_x62_Cloud_System_Alert](https://c.mql5.com/18/289/picture__35.png "Fig.1. Indicator Hans_Indicator_x62_Cloud_System_Alert")

Fig.1. Indicator Hans\_Indicator\_x62\_Cloud\_System\_Alert
