# jMaster RSI

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-01-02T14:34Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23199
- **Fichiers** : `jMaster_RSI.mq5`, `RSI_Custom_Smoothing.mq5`

> The Expert Advisor is based on the RSI Custom Smoothing indicator.

## Description

**Idea** by [jirimac](/en/users/jirimac "jirimac (jirimac)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor is based on the [RSI Custom Smoothing](/en/code/23156 "RSI Custom Smoothing") indicator. Regression is calculated before a signal is generated.

![jMaster RSI](https://c.mql5.com/18/290/jMaster_RSI__1.png "jMaster RSI")

The EA can apply one of the following three trailing types:

* ... by Pips Mode - regular trailing stop
* ... by Highest/Lowest of Range of Bars - Stop Loss is calculated as the highest/lowest of all values within N bars
* ... by High/Low of Bar x - Stop Loss is calculated as the highest/lowest price of the Nth bar

Similarly, you can choose between three Stop Loss and Take Profit options:

* ... by Pips Mode - regular Stop Loss and Take Profit
* ... by Highest/Lowest of Range of Bars - Stop Loss and Take Profit calculated as the highest/lowest of all values within N bars
* ... by High/Low of Bar x - Stop Loss and Take Profit calculated as the highest/lowest price of the Nth bar
