# Prop Firm Guardian - daily loss, max loss and profit target lock

- **Catégorie** : Experts
- **Auteur** : [Augusto Martin D'anna](https://www.mql5.com/en/users/augustodanna)
- **Publié** : 2026-11-12T18:35Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79430
- **Fichiers** : `PropFirmGuardian.mq5`

> Account guardian for prop firm rules: closes all trades and blocks trading before the daily loss or max loss limit is hit, with an optional profit target lock.

## Description

Prop Firm Guardian is a risk utility for funded and challenge accounts (FTMO-style rules). It does not open any trades. Attach it to **one** chart and it watches the equity of the **whole account** on every tick and once per second, closing everything before a prop firm limit is broken.

![How the limits act](https://c.mql5.com/18/561/prop_firm_guardian__2.png "How the limits act")

**How it works**

* **Daily loss:** when equity falls to the daily floor, it closes all positions and pending orders and blocks trading until the next day. The floor is the balance at the day start minus the daily limit, measured as a % of the initial balance (FTMO style) or of the day-start balance.
* **Max loss:** when equity falls to the max loss floor, it closes everything and blocks trading permanently (until you reset it). The floor can be static (from the initial balance) or trailing (from the highest closed balance).
* **Profit target (optional):** when equity reaches the target, it closes everything and locks the account, so a passed challenge is not given back.
* **Safety buffer:** acts a few tenths of a percent before the real limit, to leave room for slippage and spread.

While blocked, any new position (manual or from other EAs) is closed immediately, and the terminal global variable **PFG\_BLOCKED** is set (1 = until next day, 2 = permanent), so your own EAs can check it before trading. The day-start balance is rebuilt from the deal history, so the daily floor is correct even if the terminal was off at the reset time. Deposits and withdrawals are not counted as trading P/L.

![](https://c.mql5.com/18/561/guardian_panel.png)

**Inputs**

* **Initial account balance** - the starting balance of the challenge/funded account.
* **Daily loss limit, %** and **Daily limit measured as** - % of the initial balance or of the day-start balance.
* **Max loss limit, %** and **Max loss mode** - static or trailing.
* **Profit target, %** - 0 disables it.
* **Safety buffer** - act this % before the limit (default 0.5).
* **Day reset hour** - server hour when the trading day starts.
* **Also close manual trades** - if false, only trades with a magic number are closed.
* **Show status on the chart** - equity, both floors and the room left.

**Notes**

* Works on any symbol and timeframe; the chart it is attached to does not matter.
* Closing is done at market, so in fast markets the final equity can be slightly below the floor. Keep a buffer.
* To remove a permanent block, delete the global variable PFG\_BLOCKED (F3 in the terminal). It is reset automatically when you log into a different account.
* Tested in the Strategy Tester with a harness that opens random trades: daily blocks, the max loss block and the target lock all triggered before the real limits, and no position stayed open while blocked.
* Always check your own prop firm's exact rules: this tool helps, but it does not replace reading them.
