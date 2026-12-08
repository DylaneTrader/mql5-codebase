# Support and Resistance indicator for MQL5

- **Catégorie** : Indicators
- **Auteur** : [Peter Mueller](https://www.mql5.com/en/users/mullerp04)
- **Publié** : 2023-07-27T12:03Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/45132
- **Fichiers** : `SupportResistance.mq5`

> This is a custom support and resistance indicator, signaling bouncebacks and key market levels.

## Description

The basic idea behind the indicator is to check for bouncebacks between support and resistance levels. There are two input parameters: period and overlook. A support level is the lowest low in the last period bars if this value is equal to the lowest low of the last period+overlook bars. A resistance level is the highest high in the last period bars if it is equal to the highest high of the last period+overlook bars. If there are both support and resistance levels and a bounceback happens (price is between these levels) the support and resistance levels will be displayed on the chart.

In the original Indicator the i integer runs from period+overlook until rates\_total, so the for cycle is for(i = rates\_total-3;i<rates\_total;i++). But for some reason I had to change that to validate my code.

![Screenshot of indicator](https://c.mql5.com/18/165/Indicator__1.png "Screenshot of indicator")
