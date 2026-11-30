# WPR Custom Cloud Simple

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-06-22T15:16Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39767
- **Fichiers** : `WPR_Custom_Cloud.mq5`, `WPR_Custom_Cloud_Simple.mq5`

> A simple trading system using the custom indicator "WPR Custom Cloud"

## Description

### Description of the EA

The EA uses the signals of the custom indicator "WPR Custom Cloud". Signal to open a position 'BUY': the indicator left the lower zone, signal to open a position 'SELL': the indicator left the upper zone.

![WPR Custom Cloud Simple](https://c.mql5.com/18/296/2022-06-22_16h06_35__1.png "WPR Custom Cloud Simple")

Pic. 1. WPR Custom Cloud Simple

The EA checks the signal only when a new bar is born. There is no 'Stop loss', 'Take profit' or 'Trailing' in the EA. Closing positions occurs on the opposite signal.
