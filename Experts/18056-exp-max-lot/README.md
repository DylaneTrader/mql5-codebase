# EXP_MAX_LOT

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-05-29T14:11Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18056
- **Fichiers** : `EXP_MAX_LOT.mq5`

> The Expert Advisor calculates the maximum lot size that can be used to open a position using the entire free margin available on the deposit.

## Description

**Real author**: Andrey Mishustin

The Expert Advisor calculates the maximum lot size that can be used to open a position using the entire free margin available on the deposit. The calculated value is displayed in the upper right chart corner by default.

This Expert Advisor was first implemented in MQL4 and published in [Code Base at mql4.com](/en/code/10769 "MAX_LOT - indicator for MetaTrader 4") on 21.06.2012.

**Expert Advisor input parameters**:

```
//+------------------------------------------------+ 
//|  Expert Advisor input parameters               |
//+------------------------------------------------+ 
input ENUM_POSITION_TYPE PosType=POSITION_TYPE_BUY;    // Position type
//---- indicator display settings
input string Symbols_Sirname="MAX_LOT_Label_";         // Name for the indicator labels
input color IndName_Color=clrMediumSlateBlue;          // Indicator color
input uint Font_Size=15;                               // Indicator font size
input uint X_=15;                                      // Horizontal offset
input int Y_=15;                                       // Vertical offset
input ENUM_BASE_CORNER  WhatCorner=CORNER_RIGHT_UPPER; // Display corner
//+------------------------------------------------+
```

![Fig1. The EXP_MAX_LOT EA on the chart](https://c.mql5.com/18/281/picture__16.png "Fig1. The EXP_MAX_LOT EA on the chart")

Fig1. The EXP\_MAX\_LOT EA on the chart
