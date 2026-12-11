# Moving Average applied price

- **Catégorie** : Indicators
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2018-11-20T12:53Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22940
- **Fichiers** : `Moving_Average_applied_price.mq5`

> Now you can test the indicator and select the price type from the ENUM_APPLIED_PRICE enumeration

## Description

Why was there a need to improve the standard indicator? I wanted to test Moving Average indicator ([data folder]Indicators\Examples\**Custom Moving Average.mq5**) in the tetser, since this gives an idea of the connection between bars formation and the indicator. But as it turned out, you cannot select a price type from the [ENUM\_APPLIED\_PRICE](/en/docs/constants/indicatorconstants/prices#enum_applied_price_enum) enumeration for the standard Moving Average during a test.

Therefore, the **Type of price** parameter has been added. Now, it is possible to set a price type when testing for Moving Average:

![](https://c.mql5.com/18/289/2018-10-26_14h28_26__1.png)
