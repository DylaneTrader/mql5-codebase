# AutoSLTP

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-11-03T12:23Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18862
- **Fichiers** : `AutoSLTP.mq5`

> This assistant tool sets Stop Loss and Take Profit for all open orders. Symbol settings, position type, Stop Loss and Take Profit are specified in an external file.

## Description

**Author of the idea**: [Vladimir Khlystov](/en/users/cmillion), **mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

This assistant tool sets Stop Loss and Take Profit for all open orders. Symbol settings, position type, Stop Loss and Take Profit are specified in an external file.

### Requirement for the configuration file

The file should be saved as "AutoSLTP.txt" in [data folder]\MQL5\Files\AutoSLTP\AutoSLTP.txt

### The format of writing to the file

A separate line is written for each symbol and position type. The format of entry:

```
[symbol name]*[position type]*[stop loss]*[take profit]
```

### Parameters

* **[symbol name]** - is the name of the traded symbol;
* **[position type]** sets the type of position to be opened. It can be either "POSITION\_TYPE\_BUY" or "POSITION\_TYPE\_SELL".
* **[stop loss]** - Stop Loss. Set as integer values.
* **[take profit]** - Take Profit. Set as integer values.

### An example of the settings file

```
AUDCAD*POSITION_TYPE_BUY*50*96
AUDCAD*POSITION_TYPE_SELL*40*46
USDJPY*POSITION_TYPE_SELL*80*38

```
