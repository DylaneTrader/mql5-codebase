# Risk Lot Panel - position size by risk and stop distance

- **Catégorie** : Indicators
- **Auteur** : [Jefry Francisco Rodriguez Campos](https://www.mql5.com/en/users/jefryrodriguez)
- **Publié** : 2026-11-02T04:08Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78713
- **Fichiers** : `RiskLotPanel.mq5`

> On-chart panel that calculates the lot size for a given risk (% of balance, % of equity or fixed money) and stop-loss distance, using the broker's tick size and tick value. Works on forex, metals, indices and crypto.

## Description

Risk Lot Panel is a small on-chart panel that calculates the position size for a given risk and stop-loss distance. It answers the question every trader asks before an entry: how many lots can I open if I want to risk exactly this amount?

The calculation uses the broker's own contract data (tick size and loss-side tick value), so the result follows each symbol's contract specification and the account currency. It works the same on forex, metals, indices and crypto.

* Risk modes: % of balance, % of equity or a fixed amount in account currency.
* The lot is rounded down to the broker volume step and limited to the minimum and maximum volume.
* Shows the real money at risk after rounding and warns when the minimum lot already exceeds your risk.
* Shows the current spread. No trading and no buffers: the indicator only reads data and draws labels.

**Inputs**

* Risk mode: % of balance, % of equity or fixed money.
* Risk value: the percentage or the amount, depending on the mode.
* Stop-loss distance (points): distance from entry to stop loss.
* Panel corner, X/Y offsets, text and background colours.

Example (screenshot): a risk of 100 USD with a 300-point stop on EURUSD gives 0.33 lots, with a real risk of 99 USD after rounding.

![Risk Lot Panel on EURUSD H1](https://c.mql5.com/18/560/RiskLotPanel__1.png "Risk Lot Panel on EURUSD H1")
