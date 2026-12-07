# Binary tradng based on candle colors

- **Catégorie** : Indicators
- **Auteur** : [Soewono Effendi](https://www.mql5.com/en/users/seffx)
- **Publié** : 2026-01-27T06:24Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/68693
- **Fichiers** : `simple-candle-colors.mq5`

> A simple binary trading strategy that counts candle colors.

## Description

This indicator serves as a demonstration that one can send trade signals utilizing MT5 global variables.

It is up to the reader to implement the "real trading" part, for testing purpose you might want to check the following blog [https://www.mql5.com/en/blogs/post/766943](/en/blogs/post/766943) (Binomo Trading using MT5 Terminal)  
  
Please note, for best result, one shall use the 5 seconds chart of any asset.  
Candle colors are counted and majority colors will determine the trade to place, CALL or PUT, which can be reversed in the indicator settings. In the reverse case, the minority colors will determine the trade to place.  
  
 [![Settings](https://c.mql5.com/18/175/simple-candle-color-settings__1.png "Settings")](https://c.mql5.com/18/175/simple-candle-color-settings.png "https://c.mql5.com/18/175/simple-candle-color-settings.png")

One can verify the global variables used by pressing F3 to display MT5 Global Variables as shown in the following figure.  
  
 [![Global variables](https://c.mql5.com/18/175/main-simple-candle-color-settings__1.png "Global variables")](https://c.mql5.com/18/175/main-simple-candle-color-settings.png "https://c.mql5.com/18/175/main-simple-candle-color-settings.png")

Good luck and enjoy.
