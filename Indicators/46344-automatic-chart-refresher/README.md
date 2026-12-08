# Automatic Chart Refresher

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2023-09-11T22:43Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/46344
- **Fichiers** : `ChartRefresher.mq5`

> A tool which refreshes the chart automatically and will make active indicators update if something stopped plotting on the chart.

## Description

Some indicators experience a bug where the plot drops horizontally or the buffer doesn't update on the chart. The problem can be solved by refreshing the chart.

This will refresh the chart in the background by a user defined refresh period. The default is 1 which means it will be refreshing the chart every minute.

[![](https://c.mql5.com/18/298/736038405503__3.png)](https://c.mql5.com/18/298/736038405503__2.png "https://c.mql5.com/18/151/736038405503.png")
