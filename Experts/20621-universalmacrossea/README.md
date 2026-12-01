# UniversalMACrossEA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:19Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20621
- **Fichiers** : `UniversalMACrossEA.mq5`

> The EA based on two iMA (Moving Average, MA) indicators. Selecting the lot calculation mode: Manually or in the risk percentage per trade. Position trailing.

## Description

**Idea by**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)")

The EA trades on two Moving Average indicators and allows selecting the method of defining the position size: Manually (having set the **Lots** parameter to more than zero, and the **Risk** parameter to zero) or in the risk percentage of free margin per trade (having set the **Risk** parameter to more than zero and the **Lots** parameter to zero).

Stop Loss, Take Profit, and Trailing can be enabled/disabled. You can trade within a limited time period (having set the **Use Hour Trade** parameter to "true" and defined the values of the **Start Hour** and **End Hour** parameters).

The test results on H1 in the "Every Tick" mode from 2018.01.01 to 2018.05.01:

![](https://c.mql5.com/18/284/2018-05-02_16h25_55__1.png)
