# Stop Geometry Visualizer MT5

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-08-13T18:47Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76113
- **Fichiers** : `StopGeometryVisualizerMT5.mq5`

> Read-only MT5 indicator that visualizes broker Stops Level and Freeze Level references on the chart.

## Description

![Stop Geometry Visualizer MT5 read-only broker stop and freeze reference diagram](https://c.mql5.com/18/182/stop-geometry-visualizer-cover-750x500__1.png)

**Stop Geometry Visualizer MT5** is a free, read-only indicator that turns the current broker Stops Level and Freeze Level into visible chart references.

**It shows:**

* current Bid, Ask and spread
* Stops Level and Freeze Level in points and price distance
* upper reference for Buy Stop and Sell Stop Loss geometry
* lower reference for Sell Stop and Buy Stop Loss geometry
* optional freeze reference lines
* tick size, volume minimum/step/maximum and filling-mode flags
* Journal messages when the broker specification changes

**Inputs:**

* InpRefreshSeconds — timer refresh interval
* InpShowStopReferences — display Stops Level reference lines
* InpShowFreezeReferences — display Freeze Level reference lines
* InpPrintChanges — log symbol-specification changes
* color inputs — configure the reference-line colors

If a broker reports zero Stops Level or Freeze Level, the corresponding lines are intentionally omitted and the dashboard states that the current specification is zero.

**The indicator does not place, modify or delete orders.** Reference lines are diagnostic guides, not an order-approval guarantee. Always recheck the final direction-specific request against the current broker state and OrderCheck .
