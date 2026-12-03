# Prop Firm Daily Profit Lock

- **Catégorie** : Experts
- **Auteur** : [Keanu Robin Kyle Jetha Alexander](https://www.mql5.com/en/users/kikas22090322)
- **Publié** : 2026-12-03T00:16Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80411
- **Fichiers** : `DailyProfitLock.mq5`

> Daily Profit Lock is a free utility EA that protects a good trading day. Once today's profit hits your cap, it closes your trades, deletes pending orders and blocks new trades until the next day. You can set the cap as a fixed amount, a percent of balance, or a share of total profit, which suits prop-firm consistency rules. Dry run is on by default, so it only alerts until you're ready, and it never opens a trade itself.

## Description

**Daily Profit Lock: Close Trades at a Daily Profit Cap**

Most traders don't blow accounts on bad days. They give back good days. Daily Profit Lock watches today's profit and, once it reaches your cap, closes your trades, deletes pending orders and keeps the account flat until the next trading day. It never opens a trade by itself.

**How it measures today's profit**

* It adds up today's closed deals, including profit, swap, commission and fees.
* It also counts the floating profit or loss of open positions. You can switch this off.
* The day starts at a server hour you choose, 00:00 by default.

**Three ways to set your cap**

1. **Fixed amount:** for example, 500 per day.
2. **Percent of the day's starting balance:** for example, 1%.
3. **Share of total profit:** the cap grows with the account. This suits prop-firm consistency rules that limit how big your best day can be compared with total profit.

**When the cap is hit**

* Matching positions are closed at market.
* Matching pending orders are deleted.
* Any new position opened later that day is closed again.
* The lock survives a terminal restart and resets at the next day's start.

**Control what it guards**

* It can watch every position, or only the magic numbers and symbols you list. Manual trades use magic 0.
* You can run several copies with different instance names.

**Safe to try**

* Dry run is on by default, so it only alerts and closes nothing until you set Dry run = false.
* It can send popup and push alerts.
* A chart dashboard shows:
  + closed profit, open profit or loss, and today's total;
  + your cap, a progress bar, and how much room is left;
  + open positions and pending orders;
  + when the next day starts;
  + a warning if Algo Trading is switched off.

**Who it's for**

* Prop-firm traders protecting daily targets and consistency rules.
* Discretionary traders who want to stop overtrading after a strong day.
* EA users who want a hard daily ceiling on top of any strategy.

**Notes**

* Positions close at market, so slippage or gaps can make the final profit land slightly above or below the cap.
* It can't stop another program from sending an order, but it closes the new position right after it opens.
* Algo Trading must be enabled for closing to work.
* Test it on a demo account first. Trading involves risk, and this tool doesn't guarantee results.

More prop-firm tools are available on my profile.

![](https://c.mql5.com/18/563/7d34758150eb635a8e7e7a41f4071502e4242043a32e6d8851e1eaf3b4f278da__1.png)![](https://c.mql5.com/18/563/7d34758150eb635a8e7e7a41f4071502e4242043a32e6d8851e1eaf3b4f278da333__1.png)![](https://c.mql5.com/18/563/7d34758150eb635a8e7e7a41f4071502e4242043a32e6d8851e1eaf3b4f278da33333__1.png)
