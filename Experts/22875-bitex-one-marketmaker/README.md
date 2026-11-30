# BITEX.ONE MarketMaker

- **Catégorie** : Experts
- **Auteur** : [Sergey Sitnikov](https://www.mql5.com/en/users/johnyfol)
- **Publié** : 2018-12-28T12:54Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22875
- **Fichiers** : `BITEX_ONE_MarketMaker.mq5`

> The market maker robot for trading futures and swap cryptocurrency contracts

## Description

The robot works only on [www.bitex.one](https://www.bitex.one/en/ "https://www.bitex.one/en/") cryptocurrency exchange. It places a specified number of buy and sell orders considering the market depth price or a guide (fair contract price obtained from other cryptocurrency exchanges). The idea is to make money on the inefficiency of the real contract price and rebates, which the exchange pays for providing liquidity (for trading limit orders). One of the advantages of the robot is that it uses a full-fledged asynchronous model of working with transactions.

![Sample Orders](https://c.mql5.com/18/289/orders__2.png "Sample Orders")

Fig.1. Example of the robot setting the orders with max\_pos=100, shift=0.001, level\_count=3

Inputs description:

* **magic\_number** - robot ID. If there are several robots, then be sure to assign each next robot this identifier plus 100, for example, if the first robot has magic\_number = 100, then the next ones should have magic\_number = 200, 300, 400, etc.
* **price\_type** - type of price, relative to which the prices of placed orders are to be calculated. 1 - price from traded symbol's market depth, 2 - marking contract price, 3 - contract index price.
* **max\_pos** - number of contracts in each EA request.
* **shift** - shift of the first order relative to the marking price (marked purple). It is set in shares of the absolute price value, for example, if shift = 0.001 and the marking price = 6600, the closest buy and sell requests are shifted up and down from the marking price by 6.6 price points up and down (see Fig. 1)
* **level\_count** - number of quotes levels. Each subsequent request is shifted by 'shift' value relative to the previous one.

![Sample Deals](https://c.mql5.com/18/289/deals__1.png "Sample Deals")

Fig. 2. Performed deals

![Tester equity](https://c.mql5.com/18/289/tester_equity__1.png "Tester equity")

Fig. 3. Equity from the strategy tetser, BTCUSD, real tick, 79 ms of delays, profit in BTC

![Tester stats](https://c.mql5.com/18/289/tester_stats__1.png "Tester stats")

Fig. 4. Statistics from the strategy tetser, BTCUSD, real tick, 79 ms of delays, profit in BTC
