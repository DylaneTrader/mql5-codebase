# RSI Bot MT5

- **Catégorie** : Experts
- **Auteur** : [Nguyen Minh Tri](https://www.mql5.com/en/users/trinm1987)
- **Publié** : 2023-01-03T17:55Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/41739
- **Fichiers** : `RSI_Alert.mq5`

> RSI Bot, send alert buy when RSI<=20, send alert sell when RSI>=80

## Description

RSI Bot, send alert buy when RSI<=20, send alert sell when RSI>=80

Parameter:

input group             "RSI Setting"

input int                  Inp\_RSI\_ma\_period    = 30;             // RSI: averaging period

input ENUM\_APPLIED\_PRICE   Inp\_RSI\_applied\_price= PRICE\_WEIGHTED; // RSI: type of price

input double               Inp\_RSI\_LevelUP            = 80;          // RSI Fast and Slow: Level UP

input double               Inp\_RSI\_LevelDOWN          = 20;          // RSI Fast and Slow: Level DOWN

input string               Inp\_RSI\_stringUP           ="Signal Sell";// RSI Fast and Slow: Level UP label

input string               Inp\_RSI\_stringDOWN         ="Signal Buy"; // RSI Fast and Slow: Level DOWN label
