# GDS Renko Canvas

- **Catégorie** : Indicators
- **Auteur** : [Andrey Goida](https://www.mql5.com/en/users/gavaav)
- **Publié** : 2026-09-11T05:38Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/77233
- **Fichiers** : `GDS_Renko_Canvas_v0_10.mq5`

> GDS Renko Canvas is a compact educational indicator showing how a classic fixed-size Renko chart can be rendered directly in MetaTrader 5 with the standard CCanvas class. The indicator builds Renko bricks from incoming BID ticks and displays only completed bricks. Continuation requires one brick, while a reversal follows the classic two-brick rule. Unlike object-based Renko overlays, the visible chart is drawn on a single Canvas bitmap layer. This keeps the chart object list small and makes redraws on resize straightforward.

## Description

[![GDS Renko Canvas](https://c.mql5.com/18/186/Screenshot_2__3.png "GDS Renko Canvas")](https://c.mql5.com/18/186/Screenshot_2__2.png "https://c.mql5.com/18/186/Screenshot_2__2.png")

Main features:

- Classic fixed-size Renko

- BID tick construction

- Completed bricks only

- Classic two-brick reversal

- Square equal-width bricks

- Automatic number of visible bricks

- Vertically centered visible Renko range

- Real price scale on the right

- No offline charts

- No custom symbols

- No DLLs or external libraries

- One main input: Brick Size

The normal MT5 chart acts only as a host window. Its original visual settings are restored when the indicator is removed.

This CodeBase example is intended for studying Renko construction and MQL5 Canvas rendering.
