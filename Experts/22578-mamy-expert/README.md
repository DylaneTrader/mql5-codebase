# MAMy Expert

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-18T19:12Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22578
- **Fichiers** : `MAMy_Expert.mq5`, `MAMy_v3.mq5`

> MAMy v.3 indicator-based EA

## Description

**The author of the idea**: [Victor Chebotariov](/en/users/experttrader "Victor Chebotariov (ExpertTrader)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA is based on  [MAMy v3](/en/code/22574 "MAMy v.3") indicator and implements the following conditions:

1. If MA Close exceeds MA (H+L+O+C)/4, while MA (H+L+O+C)/4 exceeds MA Open - BUY.
2. If MA Close is less than MA (H+L+O+C)/4, while MA (H+L+O+C)/4 is less than MA Open - SELL.
3. If MA Close exceeds MA (H+L+O+C)/4 - CLOSE SHORT POSITION.
4. If MA Close is less than MA (H+L+O+C)/4 - CLOSE LONG POSITION.

Example for EURUSD H1:

![](https://c.mql5.com/18/288/2018-10-03_19h22_30__1.png)
