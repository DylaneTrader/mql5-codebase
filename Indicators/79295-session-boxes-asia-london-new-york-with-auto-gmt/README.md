# Session Boxes – Asia, London, New York with Auto GMT

- **Catégorie** : Indicators
- **Auteur** : [John John Gutierrez Vivas](https://www.mql5.com/en/users/saintseiyarez-gmail)
- **Publié** : 2026-12-08T12:34Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79295
- **Fichiers** : `SessionBoxes.mq5`

> Plots the Asia, London and New York trading sessions as boxes showing their high and low prices. The brokers time zone is detected automatically, with an optional alert when the price breaks out of the Asia range.

## Description

Session Boxes plots the Asia, London and New York sessions on the chart as boxes showing their high and low. Features: - Broker time zone detected automatically (manual mode available for brokers such as Deriv) - Daylight saving time adjustment for London and New York - Range of each session shown in pips - Asia high and low extended until the New York close - Optional alert when the price breaks the Asia range (pop-up or push notification) - Box colours adapt to dark and light charts Inputs: - Session times are set in GMT (winter time). With “UseDST” enabled, London and New York times shift forward by 1 hour in summer. - Broker time zone: Auto, GMT+2/+3 (New York close) or manual offset. - The number of days to display, box fill intensity, labels and Asia lines can be customised. Works on any symbol. Hidden on timeframes above H1 by default.

[![](https://c.mql5.com/18/561/Captura_de_pantalla_2026-11-08_004326__1.png)](https://c.mql5.com/18/561/Captura_de_pantalla_2026-11-08_004326.png "https://c.mql5.com/18/561/Captura_de_pantalla_2026-11-08_004326.png")
