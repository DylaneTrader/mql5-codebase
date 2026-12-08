# Custom crosshair cursor with synchronization

- **Catégorie** : Indicators
- **Auteur** : [Soewono Effendi](https://www.mql5.com/en/users/seffx)
- **Publié** : 2024-10-04T09:18Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/52538
- **Fichiers** : `xhair.mq5`

> Synchronized custom crosshair indicator showing price and (server/local) time.

## Description

Useful for multi timeframe charts to locate candle of interest.  
It converts optionally server time to local time shown as tooltip.

Press [Ctrl] or [Shift] key while moving mouse on a chart to reposition the custom crosshair cursor.

Press [Esc] to hide/show custom crosshair cursor.

**Latest update (2024-11-20)**

**Maintain hidden/show state of custom crosshair cursor on indicator start/restart.**

Indicator parameters:

* Show localtime   
  display localtime as tooltip
* Cursor color  
  color of crosshair cursor
* Cursor name  
  same cursor name will be synchronized using terminal global variable.

[![Custom Crosshair Cursor](https://c.mql5.com/18/299/xhair__3.png "Custom Crosshair Cursor")](https://c.mql5.com/18/299/xhair__2.png "https://c.mql5.com/18/156/xhair.png")

Enjoy.
