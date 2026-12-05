# EA_MARSI

- **Catégorie** : Experts
- **Auteur** : [Alexander Puzikov](https://www.mql5.com/en/users/im_hungry)
- **Publié** : 2012-06-12T10:34Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/913
- **Fichiers** : `ea_marsi_1-02.mq5`, `ema_rsi_va.mq5`

> The Expert Advisor is based on EMA_RSI_VA indicator.

## Description

The Expert Advisor is based on [EMA\_RSI\_VA](/en/code/907) indicator.

Buy signal: upward crossover of the fast line, sell signal: downward crossover of the fast line.

The EA has lot increasing option, which depends on the deposit/max.drawdown ratio.

**Testing result (EURUSD, H1):**

Without lot increasing option, every tick, from 2009 (1\_eurusd\_h1.set)

![Without lot increasing option](https://c.mql5.com/18/188/1__3.png "Without lot increasing option")

With lot increasing option, every tick, from 2009. (2\_eurusd\_h1.set):

![Lot increasing option is enabled](https://c.mql5.com/18/188/2__3.png "Lot increasing option is enabled")

Testing with 1.000$ initial deposit and lot=0.1 (3\_eurusd\_h1):

![Testing with 1.000$ initial deposit and lot=0.1 (3_eurusd_h1):](https://c.mql5.com/18/188/3__1.png "Testing with 1.000$ initial deposit and lot=0.1 (3_eurusd_h1):")

When using of lot increasing option (use\_Multpl = true) it's recommended to test it without lot increasing. The resulted maximum drawdown can be set to Max\_drawdown input parameter

Result: $600 000 with $10 000 initial deposit with lot=1.0.
