# EzoO Lot Calculator - risk based lot size panel with one-click BUY / SELL

- **Catégorie** : Experts
- **Auteur** : [Vinay Saini](https://www.mql5.com/en/users/ezoobots)
- **Publié** : 2026-11-24T12:39Z
- **Mis à jour** : 2026-11-24T14:32Z
- **Source** : https://www.mql5.com/en/code/80001
- **Fichiers** : `EzoO_Lot_Calculator.mq5`

> Risk-based lot size panel: risk (% of balance, % of equity or money) and stop loss in points give the lot. Shows money at risk, reward and margin and opens BUY / SELL with SL and TP in one click.

## Description

![](https://c.mql5.com/18/562/lot_calculator.png)

EzoO Lot Calculator is a small panel Expert Advisor that answers one question before every trade: how many lots can I trade for the risk I want to take?

Enter the risk and the stop loss in points. The panel immediately shows:

- the lot size, rounded down to the symbol's volume step and limited to the min / max volume,

- the money at risk for that lot and the reward-to-risk ratio when a take profit is set,

- the margin the trade will need.

The loss per lot is calculated with OrderCalcProfit, so it is correct for forex, metals, indices and CFDs, including symbols whose profit currency differs from the account currency.

Click the mode button to switch the risk between % of balance, % of equity and a fixed amount of money. The BUY and SELL buttons open a market order with the calculated lot, SL and TP. Before sending, the EA checks the broker stop level and the free margin, and by default it asks for confirmation.

Inputs: risk mode, risk value, default SL and TP in points, ask before opening, magic number, panel position.

The EA never trades on its own. It only opens a trade when you press BUY or SELL.
