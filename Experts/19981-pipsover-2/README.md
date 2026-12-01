# Pipsover 2

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2018-04-18T16:16Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19981
- **Fichiers** : `Pipsover_2.mq5`

> The Expert Advisor works based on the iChaikin (Chaikin Oscillator) and iMA (Moving Average, MA) indicators.

## Description

This EA is a further development of the first [Pipsover](/en/code/17163 "Pipsover - Expert Advisor for MetaTrader 5") version.

What's new in version 2:

* **Trailing Stop**
* **Break-even**, which is also the Trailing Step parameter, so it cannot be equal to 0. The operating algorithm: the EA tries to move a position to breakeven first and then it can enable Trailing Stop.
* Parameters for Moving Average and [Chaikin indicator](/en/code/20 "Chaikin Volatility (CHV) - indicator for MetaTrader 5") are available in inputs.
* Now, these two indicators are displayed on the chart after you launch the Expert Advisor on a chart.
