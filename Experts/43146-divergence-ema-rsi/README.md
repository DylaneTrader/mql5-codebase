# Divergence ema rsi

- **Catégorie** : Experts
- **Auteur** : [traderonemax](https://www.mql5.com/en/users/traderonemax)
- **Publié** : 2023-03-06T04:00Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/43146
- **Fichiers** : `Divergence_m_ema_q_rsi_close_buy_only_Alert.mq5`, `Divergence_i_ema_y_rsi_close_buy_only_EA.mq5`, `Divergence_r_ema_4_rsi_close_sell_only_Alert.mq5`, `Divergence_7_ema_w_rsi_close_sell_only_EA.mq5`

> Rsi close/ mtf use

## Description

Includes EA & Alert only with arrows.

This EA Buys when

* macd divergence occurs on 5 minute timeframe
* 1 hour stochastic main line is greater than signal line & between upper lower levels , currently 0-40
* Daily exponential moving average 9 is greater than 20
* 5 minute bar closes below 9 ema on the daily chart ( input 18 )

Closes trades on stops and targets or

closes when the rsi period 7 closes above 77 overbought level. ( input 36 )

Sell trades inversed.

These signals with default setting have a small amount of trades .

test on 1 min data on atleast 4 years back

[![a](https://c.mql5.com/18/296/2023-03-06_12_30_55-Window__3.png "a")](https://c.mql5.com/18/296/2023-03-06_12_30_55-Window__2.png "https://c.mql5.com/18/107/2023-03-06_12_30_55-Window.png") [![s](https://c.mql5.com/18/296/2023-03-06_12_31_24-Window__3.png "s")](https://c.mql5.com/18/296/2023-03-06_12_31_24-Window__2.png "https://c.mql5.com/18/107/2023-03-06_12_31_24-Window.png") [![ss](https://c.mql5.com/18/296/2023-03-06_12_31_52-Window__3.png "ss")](https://c.mql5.com/18/296/2023-03-06_12_31_52-Window__2.png "https://c.mql5.com/18/107/2023-03-06_12_31_52-Window.png") ![sss](https://c.mql5.com/18/296/wow__1.png "sss")

![sss](https://c.mql5.com/18/296/w2__1.png "sss")
