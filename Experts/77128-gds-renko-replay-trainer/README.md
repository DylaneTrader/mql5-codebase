# GDS Renko Replay Trainer

- **Catégorie** : Experts
- **Auteur** : [Andrey Goida](https://www.mql5.com/en/users/gavaav)
- **Publié** : 2026-09-08T11:11Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/77128
- **Fichiers** : `GDS_Renko_Replay_Trainer_v0_12.mq5`

> GDS Renko Replay Trainer is a free educational tool for practising manual decisions on historical Renko charts in MetaTrader 5. Load a historical interval, replay it forward and place virtual BUY or SELL trades. You can pause, advance one tick or move to the next completed Renko brick. Each virtual position has a stop loss and take profit, and the trainer records the results of your session. The tool builds fixed-size Renko bricks from historical Bid/Ask ticks, with a classic two-brick reversal. Future ticks are not used to draw the visible chart or execute virtual trades. Buy trades use Ask for entry and Bid for exit; sell trades use the opposite sides. Orders entered on the panel wait for the next replayed valid tick. Stops and targets are checked on every tick, including price gaps.

## Description

[![GDS Renko Replay Trainer](https://c.mql5.com/18/184/Screenshot_4__1.png "GDS Renko Replay Trainer")](https://c.mql5.com/18/184/Screenshot_4.png "https://c.mql5.com/18/184/Screenshot_4.png")

### Getting started

1. Compile the source and attach the EA to a new empty normal chart without indicators or drawing objects. Do not run it in Strategy Tester.

2. Set the historical start, duration and brick size. Brick size is expressed in price units: for example, 2.0 means a price movement of 2.0.

3. Press LOAD, then PLAY or NEXT BRICK.

4. Press BUY or SELL, then advance the replay to execute the virtual entry.

5. Use END to finish the session and NEW to start another. EXPORT saves the current summary.

With the default start set to zero, the trainer selects 09:00 on the previous weekday in broker server time. The default duration is six hours. The selected interval must be fully historical, and tick history must be available from your broker.

The panel shows balance, equity, maximum drawdown, closed trades, win rate, profit factor and results in R. Trade CSV files and session summaries are saved under MQL5/Files/GDS\_Renko\_Trainer.

![panel shows balance](https://c.mql5.com/18/184/Screenshot_3.png "panel shows balance")

### Scope and limitations

One symbol, one virtual position and forward-only replay. No DLL, custom symbol or external indicator is required. No real trading requests are sent, and AutoTrading is not required.

Cash results are estimates using current contract/conversion coefficients frozen at session start. Historical currency conversion, swap, margin, liquidity and execution latency are not simulated. Commission is user-defined. END values an open virtual position at the last available quote and labels the exit SESSION\_END. Session resumption and dragging SL/TP are not included in this version.

![2](https://c.mql5.com/18/184/Screenshot_2.png "2")

The historical result is not evidence of a persistent trading edge and is not a promise of future profitability.
