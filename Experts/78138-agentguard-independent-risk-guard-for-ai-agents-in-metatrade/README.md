# AgentGuard — Independent Risk Guard for AI Agents in MetaTrader 5

- **Catégorie** : Experts
- **Auteur** : [Abdelhakim Kouachi](https://www.mql5.com/en/users/kouaalgo)
- **Publié** : 2026-10-07T21:31Z
- **Mis à jour** : 2026-10-08T12:22Z
- **Source** : https://www.mql5.com/en/code/78138
- **Fichiers** : `AgentGuard.mq5`

> Independent Risk Guard for AI Agents in MetaTrader 5.

## Description

AI agents (including MCP-connected agents since build 6060) trade at machine speed — and platform safety settings alone can't catch every mistake. AgentGuard watches every open position on a 5-second timer and enforces four hard limits: maximum total volume, maximum position count, mandatory stop-loss on every position, and a daily-loss circuit breaker that closes everything and latches until the next day.  
  
It works alongside any EA, manual trading, or AI agent — it doesn't care how a position was opened, only whether it violates a limit. Status panel, alerts on every intervention, monitor-only mode for safe calibration.  
  
Free. No DLLs. It manages risk — it never generates signals.

[![AgentGuard panel — ARMED state during normal operation](https://c.mql5.com/18/559/0001__1.png "AgentGuard panel — ARMED state during normal operation")](https://c.mql5.com/18/559/0001.png "https://c.mql5.com/18/559/0001.png") [![No stop-loss detected — XAUUSD SELL 3.00 lots flagged and alerted](https://c.mql5.com/18/559/0002__1.png "No stop-loss detected — XAUUSD SELL 3.00 lots flagged and alerted")](https://c.mql5.com/18/559/0002.png "https://c.mql5.com/18/559/0002.png") [![Catching a cascade of stop-loss violations in real time](https://c.mql5.com/18/559/000_3__1.png "Catching a cascade of stop-loss violations in real time")](https://c.mql5.com/18/559/000_3.png "https://c.mql5.com/18/559/000_3.png") [![Experts log — every detection and intervention recorded](https://c.mql5.com/18/559/0_0074__1.png "Experts log — every detection and intervention recorded")](https://c.mql5.com/18/559/0_0074.png "https://c.mql5.com/18/559/0_0074.png")
