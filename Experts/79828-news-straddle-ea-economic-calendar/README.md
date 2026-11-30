# News Straddle EA Economic Calendar

- **Catégorie** : Experts
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-11-20T10:30Z
- **Mis à jour** : 2026-11-30T00:24Z
- **Source** : https://www.mql5.com/en/code/79828
- **Fichiers** : `News_Straddle_EA_Economic_Calendar.mq5`

> News trading EA for Gold (XAUUSD) and forex: places a Buy Stop and a Sell Stop seconds before each release of the MT5 economic calendar, one cancels the other, stop loss, take profit and trailing in points. Open source code.

## Description

Gold (XAUUSD) and the USD pairs can move hundreds of points in the first seconds after a high impact release. This EA reads the economic calendar built into MetaTrader 5 and, a few seconds before each release of the chart currencies, places a Buy Stop above the price and a Sell Stop below it, 100 points away by default.

When one side is filled the other one is deleted (one cancels the other). If nothing is filled, both orders are deleted 60 seconds after the release. Each trade has its own stop loss and take profit in points, and a trailing stop takes over once the trade is in profit.

News slippage is real. On a fast release the stop order can fill far from its price and the spread can widen a lot, so test it on a demo account with your broker before going live.

![News Straddle EA placing a Buy Stop and a Sell Stop before a USD high impact release on a XAUUSD M1 chart in MetaTrader 5](https://c.mql5.com/18/562/xpro_news_straddle_ea.png)

### Settings

* **News currencies**: CAD, AUD, NZD, GBP, USD by default. Only the currencies of the chart symbol are used, so on XAUUSD it trades the USD news and on GBPUSD the GBP and USD news.
* **Seconds before the news** to place the orders (30) and **seconds after** to delete the unfilled ones (60).
* **High, medium and low impact**: high and medium on, low off.
* **Pending distance**: 100 points. **One cancels the other**: on.
* **Lot size**: 0.01, fixed.
* **Take profit** 300 points and **stop loss** 200 points, 0 turns either off.
* **Trailing stop**: 100 points distance, starts at 150 points of profit, moves in steps of 20 points. 0 turns it off.
* **Magic number**, order comment, slippage, and **vertical lines** on the coming news with a colour per impact.

### What it needs

The MT5 economic calendar, which needs a live connection. The calendar does not run in the Strategy Tester, so the EA places no orders there and you have to try it on a demo account. Any symbol whose base or profit currency is in the list. Distances, stop loss and take profit are raised to the broker minimum stop level when they are below it. Free margin for both orders is checked before anything is sent, and the news is skipped if it is not enough. After a restart it takes back its own pending orders by magic number and does not place a second pair for the same release.

### Make it yours

Try it on a demo account on XAUUSD, EURUSD, GBPUSD, US30 or NAS100 around NFP, CPI or the rate decisions and look at the real fill price and spread of your broker in those seconds. Then adjust the distance and the stop loss to that symbol. A risk based lot, a daily loss limit or a filter that only trades a list of event names are easy additions. PlaceSet, ManageSets and Trailing are short functions you can copy into your own EA, and LoadCurrency is a clean example of reading CalendarValueHistory.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. Questions, suggestions and your own tests are welcome in the comments below. Provided as is, use at your own risk.

Related: [Opening Range Breakout EA Gold](https://www.mql5.com/en/code/79822 "https://www.mql5.com/en/code/79822"), [Daily Loss and Profit Lock](https://www.mql5.com/en/code/79825 "https://www.mql5.com/en/code/79825"), [Trailing Stop Breakeven Manager](https://www.mql5.com/en/code/79064 "https://www.mql5.com/en/code/79064"), [Risk Lot Size Calculator Panel](https://www.mql5.com/en/code/79402 "https://www.mql5.com/en/code/79402").

### Changelog

v1.0 (2026-11-20): initial release.
