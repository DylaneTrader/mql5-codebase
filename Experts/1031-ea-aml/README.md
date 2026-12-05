# EA_AML

- **Catégorie** : Experts
- **Auteur** : [Alexander Puzikov](https://www.mql5.com/en/users/im_hungry)
- **Publié** : 2012-10-30T16:12Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1031
- **Fichiers** : `aml.mq5`, `ea_aml_1-01.mq5`

> Expert Advisor that trades based on the AML indicator, at the intersection of the bar with the indicator line.

## Description

Expert Advisor that operates based on the AML indicator. There is a buy signal when a bar closes above the indicator line (while open below the line), and a sell signal when a bar closes below the indicator line (while open above the line).  

Tester report on all ticks for EURUSD starting from 2005 without the lot increase.

![](https://c.mql5.com/18/186/noIncrease_EURUSD2005__1.png)

With the lot increase (max. lot limit = 50.0)

![](https://c.mql5.com/18/186/Use_increase__1.png)

All Expert Advisor parameters (except for the indicator settings) are not used when 0. The Expert Advisor features a built-in function for setting the maximum allowable

lot when exceeding your DC limit. The key features of the settings:

* SL/TP are set after opening a position.

* N\_modify\_sltp sets the number of times the sl/tp shall be set in case of a failed attempt.

* use\_opposite reverses the position when the signal changes.

* Max\_drawdown is the function for the lot increase relative to the given drawdown in the currency of the deposit. It should be set at the value no less than the max. equity drawdown.

This Expert Advisor can be a great base for a stable and profitable trading robot.
