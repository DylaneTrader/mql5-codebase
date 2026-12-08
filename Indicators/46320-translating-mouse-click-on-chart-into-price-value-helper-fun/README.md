# Translating mouse click on chart into price value (Helper function)

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2023-09-09T23:42Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/46320
- **Fichiers** : `GetGridVals.mq5`

> This is a helper function which enables you to find the price of the symbol (the prices on the Y-axis) wherever you click the mouse on the chart. Using OnChartEvent, we don't have an MQL5 function in the API to do this, we can only obtain X and Y pixel values with mouse click.

## Description

This is a helper function to allow you to translate the (x, y) pixel value to the price which you see on the Y-axis, using a click press with OnChartEvent.

![](https://c.mql5.com/18/196/2927355447577__1.png)
