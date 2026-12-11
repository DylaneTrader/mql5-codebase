# TrendLineAlert_V2

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-18T19:12Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22583
- **Fichiers** : `TrendLineAlert_V2.mq5`

> The indicator displays a sloping trend line. Its parameters are set when the indicator is launched by a trader. The trend line defines the signal trigger level. The trend line breakthrough activates signals accompanied by emails and push notifications.

## Description

The indicator displays a sloping trend line. Its parameters are set when the indicator is launched by a trader. The trend line defines the signal trigger level. The line breakthrough activates signals accompanied by emails and push notifications.

During the first launch, the line that sets the trigger level is colored gray and remains inactive.

![Fig. 1. TrendLineAlert_V2 indicator. Inactive trend line](https://c.mql5.com/18/288/picture_1__17.png "Fig. 1. TrendLineAlert_V2 indicator. Inactive trend line")

Fig. 1. TrendLineAlert\_V2 indicator. Inactive trend line

When a trader changes the line position on the chart, it becomes active and changes its color to red.

![Fig. 2. TrendLineAlert_V2 indicator. Active trend line.](https://c.mql5.com/18/288/picture_2__17.png "Fig. 2. TrendLineAlert_V2 indicator. Active trend line")

Fig. 2. TrendLineAlert\_V2 indicator. Active trend line

As soon as the price reaches the trigger line, the indicator activates alerts or audio signals.

![Fig. 3. TrendLineAlert_V2 indicator. Activating an alert](https://c.mql5.com/18/288/picture_3__1.png "Fig. 3. TrendLineAlert_V2 indicator. Activating an alert")

Fig. 3. TrendLineAlert\_V2 indicator. Activating an alert

The indicator provides signals at each tick, during which the line remains broken till the signal limit is reached. The limit is specified by the AlertTotal external variable (number of signals) in the indicator settings. After that, the trigger line is colored gray and becomes inactive until moved to required levels by a trader with the corresponding color change.

```
//+------------------------------------------------+
//| Indicator inputs                               |
//+------------------------------------------------+
input string level_name="Trend_Level_1";                            //trigger level name
input string level_comment="trend trigger level";                   //trigger level comment
input color active_level_color=clrRed;                              //activated level color
input color inactive_level_color=clrGray;                           //triggered level color
input ENUM_LINE_STYLE level_style=STYLE_SOLID;                      //trigger level style
input ENUM_WIDTH level_width=w_3;                                   //trigger level width
input bool AlertON=true;                                            //Allow alerts
input uint AlertTotal=3;                                            //number of signals
input bool EMailON=false;                                           //Allow emails
input bool PushON=false;                                            //Allow push notifications
input bool Deletelevel=true;                                        //remove level settings when changing timeframe
```
