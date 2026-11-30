# Starter

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-18T19:07Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22647
- **Fichiers** : `Starter.mq5`

> Position volume calculation based on trading history. The Expert Advisor applies iCCI (Commodity Channel Index) and iMA (Moving Average) indicators. Trailing is present as well.

## Description

**The author of the idea** - [Collector](/en/users/collector "Collector (Collector)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA applies position volume calculation based on trading history:

* Maximum Risk in percentage
* Decrease factor (activated if loss-making trades are detected)
* History days - number of analyzed days in history from the current date

The EA applies iCCI (Commodity Channel Index) and iMA (Moving Average) indicators, as well as trailing.

For iCCI (Commodity Channel Index), **CCI level** is set as an integer, since this allows rounding the indicator values. Also, **CCI current bar** and **CCI previous bar** are set. These are the bars CCI values are taken from.

For iMA (Moving Average), only **MA bar current** is set. The previous bar for MA is **MA bar current+1**. Also, the **MA delta** parameter is set for MA - difference between the current and the previous bars.
