# DPO - MA modified

- **Catégorie** : Indicators
- **Auteur** : [Mohamed Hassan Mohamed Hassan Alsherbiny](https://www.mql5.com/en/users/darsherb)
- **Publié** : 2024-07-12T14:42Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/50822
- **Fichiers** : `DPO_modified.mq5`

> main point is changing of MA curve to horizontal line and DPO curve shall represent to distance from close price to zero level or MA curve

## Description

MA modified DPO facilitate controlling all parameters of MA (MA period , MA mode , MA applied price) to change required MA curve to horizontal line and can easily used as support or resistance level

![Detrended Price Oscillator - MA modified](https://c.mql5.com/18/197/DPO_modified_screenshot_1__1.png "Detrended Price Oscillator - MA modified")

[![DPO modified Setup Menu](https://c.mql5.com/18/197/DPO_modified_setup__3.png "DPO modified Setup Menu")](https://c.mql5.com/18/197/DPO_modified_setup__2.png "https://c.mql5.com/18/155/DPO_modified_setup.png")

Calculation:

> DPO = close - MA (mode, price, DPO\_period)

Where :

> * DPO - DPO indicator value
> * close - close price of bar;
> * mode - applied method to calculate MA (SMA, EMA, SMMA, LWMA)
> * price - applied price to calculate MA
> * DPO\_period - period applied to calculate MA.

MT4 version available at [https://www.mql5.com/en/code/50863](/en/code/50863)
