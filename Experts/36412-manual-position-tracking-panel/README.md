# Manual Position Tracking Panel

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2025-04-04T10:53Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/36412
- **Fichiers** : `Manual_Position_Tracking_Panel.mq5`, `CheckGroupKVN.mqh`

> Panel based on CDialog class. Work on the current symbol. Deleting, setting Take Profit, setting Breakeven on a group of positions

## Description

### Idea of the Expert Advisor Utility

The panel sorts BUY positions in ascending order  and  SELL positions in price order. The sorted positions are displayed in the panel: a maximum of five BUY and five SELL positions.

![Manual Position Tracking Panel](https://c.mql5.com/18/161/2021-09-13_07h08_26.png "Manual Position Tracking Panel")

Fig. 1. Manual Position Tracking Panel

Positions are selected via checkboxes. Three actions are available for selected positions:

* Remove Take Profit
* Set Take Profit (the value is set in the input parameter**'Take Profit**') from the opening price.
* Set Take Profit to the Breakeven point
