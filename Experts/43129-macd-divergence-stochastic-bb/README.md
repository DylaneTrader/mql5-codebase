# Macd Divergence Stochastic & BB

- **Catégorie** : Experts
- **Auteur** : [traderonemax](https://www.mql5.com/en/users/traderonemax)
- **Publié** : 2023-03-05T04:59Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/43129
- **Fichiers** : `divergence_alert2.mq5`, `Divergence_EA_BB.mq5`, `Divergence_EA_pip_sl_tp.mq5`

> MTF divergence settings

## Description

![d](https://c.mql5.com/18/296/2023-03-05_15_18_14-Strategy_Tester_Visualization___divergence_alert2_on_EURUSD7H1_from_2017_06_14_t__1.png "d")

This expert identifies macd divergence when

BUYS

* stochastic main line > signal line
* stochastic is between oversold levels ( control over duration how long has stochastic between these lvls input **candle period 9 & 10** )
* Closes trades based on the upper bollinger band level at the time trade is taken. stops are set at 100 % equal to target **stoplosspercentTP**
* All indicators including the macd divergence are multi time frame capable .

Example you could have divergence occur on 4 hr timetrame , stocastic confluence on the 30min chart . and Targets and stops on the 5 minute bollinger band levels.

Sell inverse.

\*The EA only trades if there is no other open trades\*

Include alert only EA

\* when changing the timeframe settings must use 1 minute open data to **test** \*

enjoy

![a](https://c.mql5.com/18/296/2023-03-05_14_42_29-32918_-_ThinkMarkets-Live_-_Hedge_-_TF_Global_Markets_kAustr_Pty_Ltd_-_uEURUSDhH__1.png "a")
