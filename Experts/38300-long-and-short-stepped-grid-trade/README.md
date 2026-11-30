# Long and Short Stepped Grid Trade

- **Catégorie** : Experts
- **Auteur** : [Xiao Hua Feng](https://www.mql5.com/en/users/sherriew)
- **Publié** : 2022-02-21T07:54Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/38300
- **Fichiers** : `TurnGrid.mq5`

> Proportional grid distance, open long and short orders at the same time, skip two grids to take profit; When the equity recaches the take profit of setting, close all positions and restart.

## Description

Set grid distance.

Open a long order for the price fall a grid distance, and o pen a short order for the price rise a grid distance.

When the price rise two grid distance, close the position.

The fund of frist time open position is one-tenth of the required for a grid, and then two-tenths, and so on.

When the equity recaches the take profit of setting, close all positions and restart.

The backtest of EOS/USDT in 2021/1/1-2021/8/31. The parameters use the default parameters in the code.

![](https://c.mql5.com/18/195/ecfp_20220219174234__1.png)

![](https://c.mql5.com/18/195/c5ju_20220219174247__1.png)

The backtest of AUD/USD in 2021/1/1-2021/6/30. 

![](https://c.mql5.com/18/195/03__1.png)

![](https://c.mql5.com/18/195/04__1.png)

![](https://c.mql5.com/18/195/05__1.png)
