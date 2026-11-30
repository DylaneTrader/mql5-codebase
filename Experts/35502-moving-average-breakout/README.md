# Moving average breakout

- **Catégorie** : Experts
- **Auteur** : [traderonemax](https://www.mql5.com/en/users/traderonemax)
- **Publié** : 2021-07-02T09:54Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/35502
- **Fichiers** : `M_A_break_mt5_buy.mq5`, `M_A_break_mt5_sell.mq5`

> trending breakout

## Description

Trending moving averages with a breakout input .

Input explanation , i'll explain as a buy trade and sells would be inverse.

inp1 20 ema greater than 30ema

inp2 30 ema greater than 50ema

inp3 open of breakout bar is above 30ema

input4 breakout settings

quite bar count is the number of bar back the breakout is higher than

quite bar range is in pips minimum range of the quite bars.

inpulse strength . set at 1.1 meaning the breakout is atleast 10% above the highs of the breakout quite bar range

set step value for optimization at 0.1 and start at 1 to about 5

input 5 wick length in % value of the whole bar

optimize from 0-100

inp5 minimum and maximum size in pips of the breakout bar.

inp6 the low of the breakout bar must equal or be lower than the 20 ema.

and volume lots stop loss target in pips.

![o](https://c.mql5.com/18/294/Screenshot_112__1.png "o")

![a](https://c.mql5.com/18/294/Screenshot_107__1.png "a")                        ![b](https://c.mql5.com/18/294/Screenshot_108__1.png "b")
