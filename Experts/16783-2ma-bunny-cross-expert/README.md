# 2MA Bunny Cross Expert

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-07-09T10:28Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16783
- **Fichiers** : `2MA_Bunny_Cross_Expert.mq5`

> An Expert Advisor based on two indicators iMA (Moving Average, MA).

## Description

**Idea by**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA works only when a new bar appears. Only one input is needed - the lot size: Either a permanent lot size (parameter "**Lots**" is above zero and parameter "**Risk**" is zero) or a dynamic lot size in risk percents (parameter "**Risk**" is above zero and parameter "**Lots**" is zero).

The EA uses two indicators iMA with hard-coded settings:

![2MA Bunny Cross Expert indicators](https://c.mql5.com/18/279/2MA_Bunny_Cross_Expert_indicators__1.png "2MA Bunny Cross Expert indicators")

Exemplary signals to open BUY and SELL:

![2MA Bunny Cross Expert](https://c.mql5.com/18/279/2MA_Bunny_Cross_Expert__1.png "2MA Bunny Cross Expert")

When a BUY signal appears, the SELL positions close, and vice versa: When a SELL signal appears the BUY positions close.
