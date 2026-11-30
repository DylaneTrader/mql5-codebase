# Simple Profit By Periods Panel 2 Extended

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-05-05T16:08Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39254
- **Fichiers** : `Simple_Profit_By_Periods_Panel_2_Extended.mq5`

> Советник-утилита. Показывает суммарную прибыль за несколько периодов (сумму и в %), количество сделок за несколько периодов. Расчёт по заданному символу и magic number

## Description

### The idea of a utility EA

**Added** : symbol (' **Symbol** ') and magic number (' **Magic number** ')

A simple panel based on [OBJ\_LABEL](/ru/docs/constants/objectconstants/enum_object/obj_label) graphical objects. According to the specified symbol (' **Symbol** ') and magic number (' **Magic number** '), the panel displays the profit (in total and in percentage) on the trading account for the day, for the week and for the month. The origin is the calculated date of the day. For example, if it is Saturday, then the date of the day is Friday. Accordingly, in the calculation of profit, you must remain in the month of the settlement day.

Additionally, the amount of transactions for   day , week and   per month.  

![Simple Profit By Periods Panel 2 Extended](https://c.mql5.com/18/295/Simple_Profit_By_Periods_Panel_2_Extended__1.png "Simple Profit By Periods Panel 2 Extended")

Rice. 1. Simple Profit By Periods Panel 2 Extended
