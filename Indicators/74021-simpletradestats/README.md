# SimpleTradeStats

- **Catégorie** : Indicators
- **Auteur** : [Eduard Gluhov](https://www.mql5.com/en/users/rus-lot)
- **Publié** : 2026-07-28T14:37Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/74021
- **Fichiers** : `SimpleTradeStats.mq5`

> Statistics on closed trades. The indicator shows trading results, filtered by magic number.

## Description

[![](https://c.mql5.com/18/180/SimpleTradeStats__1.png)](https://c.mql5.com/18/180/SimpleTradeStats.png "https://c.mql5.com/18/180/SimpleTradeStats.png")

Statistics on closed trades. The indicator displays trading results, filtered by magic number.

Parameters:

```
FilterCurrentMagic = true;  // Filter by current Magic
CurrentMagicNumber = 0;     // Magic number (0 = auto)
ProfitColor = clrLime;      // Profit colour
LossColor   = clrRed;       // Colour of losses
NeutralColor = clrGray;     // Neutral colour
HistoryDays  = 0;           // Time period (0 = all time, 1 = today, 7 = week, 30 = month)
 VertOffset   = 0;           // Vertical offset
FontSize     = 10;          // Font size
FontName     = "Arial";     // Font name
ShowDateTime = true;        // Display date/time
```
