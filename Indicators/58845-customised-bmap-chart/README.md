# Customised bmap chart

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2025-05-30T11:50Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/58845
- **Fichiers** : `bmap.mq5`

> This is a custom indicator for MetaTrader 5 whose sole purpose is to display a BMP image on the chart, centred on the screen

## Description

This is a custom indicator for MetaTrader 5 whose sole purpose is to display a BMP image on the chart, centred on the screen. What is it for? It is used to display a static image (such as a logo, personal branding, chart message or reminder) directly on the trading chart, without affecting the analysis and market data.  
  
 How does it work? It creates an OBJ\_BITMAP\_LABEL object to display an image (2.bmp) from the MQL5Images folder. It automatically calculates the centre of the chart and places the image there. It updates the position of the image on each new tick so that it is always centred, even if the window is resized.

[![EXAMPLE](https://c.mql5.com/18/162/Captura_de_pantalla_2025-04-29_212624__1.png "EXAMPLE")](https://c.mql5.com/18/162/Captura_de_pantalla_2025-04-29_212624.png "https://c.mql5.com/18/162/Captura_de_pantalla_2025-04-29_212624.png")
