# Simple label indicator that shows Amplitude, Spread and Clock (time)

- **Catégorie** : Indicators
- **Auteur** : [Mateus Matucuma Teixeira](https://www.mql5.com/en/users/brmateus2)
- **Publié** : 2021-05-14T20:59Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/34777
- **Fichiers** : `Stats_on_Amplitudeg_Spread_and_Clock.mq5`

> This simple indicator is just a statistical label showing Last and Current Candle Amplitude (MinMax), Last and Current Day Amplitude, Current Tick Amplitude and Time Remaining for next Candle. It also shows Server Time (Market Watch) and Local PC Time so you can focus more on the graph and adapt to market hours.

## Description

The indicator uses up to three named Label objects, with selectable color, font size, offsets, date formatting and a statistical text showing Last and Current Candle Amplitude (MinMax), Last and Current Day Amplitude, Current Tick Spread and Time Remaining for next Candle. This indicator is useful if you wanna focus more on the charts and less on Market Watch or related windows, or publish a chart with date formatting, it will also show the Server/Broker Time, Local Time and Timezone Offsets.

Changelog

v1.07 Some changes

v1.06 Increased debuggable information, implemented a latency to OnTimer() calls (this has nothing to do with Server Latency, just OnTimer() events)

v1.05 Some fixes

v1.02 Implemented a few incompleted functions (not used/not called), implemented and updated error checks, updated stats timer to not show negative values.

[![Example usage](https://c.mql5.com/18/294/Stats_on_Amplitudea_Spread_and_Clock__1.png "Example usage")](https://c.mql5.com/18/294/Stats_on_Amplitude1_Spread_and_Clock__1.png "https://c.mql5.com/18/97/Stats_on_Amplitude1_Spread_and_Clock.PNG")
