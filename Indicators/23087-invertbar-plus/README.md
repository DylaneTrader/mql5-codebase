# InvertBar_Plus

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-11-20T12:45Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23087
- **Fichiers** : `InvertBar_Plus.mq5`

> The inverted chart of the current financial instrument, displaying Ask and Bid price levels in the form of colored bars in the additional window

## Description

The inverted chart of the current financial instrument, displaying Ask and Bid price levels in the form of colored bars in the additional window.

```
//+----------------------------------------------+
//|  INDICATOR INPUT PARAMETERS                  |
//+----------------------------------------------+
input bool AskShow=true;                       // display Ask
input color AskColor=clrBlue;                  // Ask line color
input ENUM_LINE_STYLE AskStyle=STYLE_SOLID;    // Ask line style
input bool BidShow=true;                       // display Bid
input color BidColor=clrRed;                   // Bid line color
input ENUM_LINE_STYLE BidStyle=STYLE_SOLID;    // Bid line style
input int IndicatorDigits=6;                   // indicator display accuracy format
```

![Fig. 1. Bar_Plus indicator](https://c.mql5.com/18/290/picture__55.png "Fig. 1. Bar_Plus indicator")

Fig. 1. Bar\_Plus indicator
