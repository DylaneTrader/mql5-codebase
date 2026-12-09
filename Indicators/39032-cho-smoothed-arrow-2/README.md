# CHO Smoothed Arrow 2

- **Catégorie** : Indicators
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-04-18T17:30Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39032
- **Fichiers** : `CHO_Smoothed_Arrow_2.mq5`

> Version 2. Indicator based on 'Chaikin Oscillator, CHO'. Line intersection of 'CHO' and 'smoothed CHO'

## Description

### The idea of the indicator

Display 'Arrow' in the main window if two lines intersect: 'CHO' and 'Smoothed CHO'. Version 2 has more stringent signal checking: the 'BUY' signal can only form below the zero line, and the 'SELL' signal can only form above the zero line.

![CHO Smoothed Arrow 2](https://c.mql5.com/18/295/CHO_Smoothed_Arrow_2__1.png "CHO Smoothed Arrow 2")

Rice. 1. CHO Smoothed Arrow 2

Please note that this is an oscillator and two strategies can be applied:

\* apply additional filter from trend indicator

\* gain position on each signal
