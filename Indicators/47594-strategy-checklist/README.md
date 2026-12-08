# Strategy Checklist

- **Catégorie** : Indicators
- **Auteur** : [Carlos Oliveira](https://www.mql5.com/en/users/cv4ever)
- **Publié** : 2023-12-09T20:28Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/47594
- **Fichiers** : `FXTT_StrategyChecklist.mq5`

> This indicator allows you to define a checklist for you to manually check and confirm your strategy before entering into a trade.

## Description

This is the MT5 port of an indicator that I implemented for my personal use.

It allows you to define a checklist that helps you check your rules before opening a trade.

Keep in mind that this is not automatic. You must manually define the checks and mark them as according to your strategy.

![Strategy Checklist](https://c.mql5.com/18/298/FxTT_Strategy_Checklist__2.png "Strategy Checklist")

**Settings**

* TAG - Allows you to have more than one instance of this indicator on a chart. Keep in mind that the instances must all have different TAG values.
* **Window Position** - Allows you to define the default position where the window is opened.
* **Check01...Check20** - Allow you to define the rules of your checklist.
