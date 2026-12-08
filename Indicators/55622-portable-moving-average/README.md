# Portable Moving Average

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2025-02-03T14:35Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/55622
- **Fichiers** : `Portable_Moving_Average.mq5`, `Portable_Moving_Average_bSeries_versione.mq5`

> Calculate a moving average in one function call. Code that can easily be transported between different projects.

## Description

This is simply an indicator that professionally instantiates a moving average, and makes the code very portable so that it can be copied and pasted into bigger indicator projects.

It's educational code for beginners. In one script the moving average is calculated from oldest to newest data, in the series version the moving average is calculated from the most recent data to oldest data.

The moving average is calculated in one function call inside OnCalculate. There is nothing amazing about this, it's just to create organization and portability. You can do this with any of the mql indicator functions.

[![Portable moving average](https://c.mql5.com/18/159/portable_moving_average__1.PNG "Portable moving average")](https://c.mql5.com/18/159/portable_moving_average.PNG "https://c.mql5.com/18/159/portable_moving_average.PNG")
