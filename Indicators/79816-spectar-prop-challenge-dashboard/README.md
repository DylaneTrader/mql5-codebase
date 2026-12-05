# Spectar Prop Challenge Dashboard

- **Catégorie** : Indicators
- **Auteur** : [Dusan Djermanovic](https://www.mql5.com/en/users/pveliki)
- **Publié** : 2026-11-20T09:59Z
- **Mis à jour** : 2026-11-20T11:09Z
- **Source** : https://www.mql5.com/en/code/79816
- **Fichiers** : `SpectarPropChallengeDashboard.mq5`

> Read-only panel with the numbers a prop-style challenge is judged on: today's result from server midnight (closed plus floating), room to your daily loss limit, static or trailing overall floor, profit target and trading days.

## Description

![](https://c.mql5.com/18/562/prop_challenge_dashboard_600x500__1.png)

Most challenge rules come down to a handful of numbers, and MetaTrader 5 does not show them in one place. This indicator puts them in a single panel on the chart and updates it every second.

### What the panel shows

* **Day start:** the balance at broker server midnight, worked out from your deal history, so it is correct even if the panel was not running at midnight. Optionally the higher of balance and equity at midnight, if the panel was running then.
* **Today:** closed trades plus floating P/L since server midnight.
* **Daily limit room:** how much is left before your own daily loss figure, and the equity level where that figure is reached.
* **Overall floor:** static (start balance minus max loss) or trailing (highest closed balance minus max loss), with an option to stop trailing at the start balance.
* **Profit target** progress and the number of **trading days** since your start date.

Colours change to orange when a limit is used past your warning level and to red when it is reached.

### Inputs

Every figure is typed by you; nothing is preset, and 0 switches a line off: start balance, start date, daily loss limit, how the daily limit is measured, overall max loss, static or trailing floor, profit target, minimum trading days, warning level, corner, position and font size.

### What it does not do

It never opens, modifies or closes anything. No DLLs and no web requests. Rule sets differ between firms and change over time: check the exact wording of your own firm's rules and compare the panel with the figures your firm reports.
