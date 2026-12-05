# Closed-bar alert example

- **Catégorie** : Indicators
- **Auteur** : [Lucian Scripcariu](https://www.mql5.com/en/users/lucexact9)
- **Publié** : 2026-11-22T00:41Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79881
- **Fichiers** : `ClosedBarAlertExample.mq5`

> An MQL5 indicator example that checks the latest closed candle and suppresses duplicate alerts.

## Description

A small MQL5 indicator for developers who want to stop duplicate alerts on the same candle. By default, it writes to the Experts log; popups are optional. It ignores the candle already closed when you attach it and starts checking from the next close. The candle rule is an example. The indicator does not place orders.

By default, InpWriteJournal writes to the Experts log. Enable InpPopup if you also want a popup. The indicator checks the latest closed candle; it does not replay missed candles after a pause.

Save ClosedBarAlertExample.mq5 under MQL5/Indicators, then compile it in MetaEditor.![Closed-bar alerts in MetaTrader 5](https://c.mql5.com/18/562/MT5-closed-bar-alerts-750x500__1.png)
