# Restart-Safe EA Template - no duplicate entries after a restart

- **Catégorie** : Experts
- **Auteur** : [Jefry Francisco Rodriguez Campos](https://www.mql5.com/en/users/jefryrodriguez)
- **Publié** : 2026-11-02T04:13Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78715
- **Fichiers** : `RestartSafeEA.mq5`

> Expert Advisor template that shows safe execution practices: closed-bar signals once per bar, no duplicate entries after an MT5 or VPS restart, spread and stop-level checks, normalised volume and a log line for every decision.

## Description

Restart-Safe EA Template is a clean Expert Advisor skeleton that shows execution practices many EAs miss. The most common problem it solves: after MetaTrader or the VPS restarts, the EA sees the same signal again and opens a duplicate trade.

* Signals are evaluated only on closed bars and only once per bar.
* The last processed bar is stored in a terminal global variable, so a restart never repeats a signal.
* One position per symbol and magic number, recognised again after a restart.
* Spread filter, broker stop-level check and volume normalisation.
* Every decision (entry sent, signal skipped and why, broker retcode) is written to the Experts log.

The included signal is a simple moving-average cross for demonstration only: replace the GetSignal() function with your own rules. This is an educational template, not a profitable strategy. Suggested for testing: EURUSD M15.

**Inputs**

* Fast and slow MA periods and MA method (demo signal).
* Lot size, stop loss and take profit in points (0 = none).
* Maximum spread in points, magic number and maximum deviation.

Screenshot: Experts log in the Strategy Tester showing entries and skipped signals with their reason.

![Experts log of the Restart-Safe EA Template in the Strategy Tester](https://c.mql5.com/18/560/RestartSafeEA_log.png "Experts log of the Restart-Safe EA Template in the Strategy Tester")
