# MAMy v3

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2018-12-18T19:12Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22574
- **Fichiers** : `MAMy_v3.mq5`

> The indicator based on three moving averages

## Description

**The author of the idea**: [Victor Chebotariov](/en/users/experttrader "Victor Chebotariov (ExpertTrader)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The indicator is based on three moving averages. If we attach these MAs to the chart, we get something similar to Alligator. The operation principle is similar as well.

1. If MA Close exceeds MA (H+L+O+C)/4, while MA (H+L+O+C)/4 exceeds MA Open - BUY.
2. If MA Close is less than MA (H+L+O+C)/4, while MA (H+L+O+C)/4 is less than MA Open - SELL.
3. If MA Close exceeds MA (H+L+O+C)/4 - CLOSE SHORT POSITION.
4. If MA Close is less than MA (H+L+O+C)/4 - CLOSE LONG POSITION.

### The indicator shows these signals using two lines:

1. Green line shows buy/sell signals. If the zero line is crossed upwards - BUY, downwards - SELL.
2. Red line shows market exit signals. If the zero line is crossed upwards - CLOSE SHORT POSITION, downwards - CLOSE LONG POSITION.

![MAMy v.3](https://c.mql5.com/18/288/MAMy_v_3__1.png "MAMy v.3")
