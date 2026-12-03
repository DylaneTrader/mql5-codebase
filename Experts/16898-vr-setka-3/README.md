# VR---SETKA---3

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T17:10Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16898
- **Fichiers** : `VR---SETKA---3.mq5`

> VR---SETKA---3 - MetaTrader 5 Expert Advisor. This is a continuation of VR---SETKA . The EA is based on the martingale principle. Grid. Martingale. Use only on hedge accounts.

## Description

**Author of the idea** — [Vladimir Pastushak](/en/users/voldemar "Vladimir Pastushak (VOLDEMAR)"), **author of the mq5 code** — [barabashkakvn](/en/users/barabashkakvn).

I have developed this EA based on my own trading experience. The market and the price are chaotic entities with no laws, therefore forecasting future movements is meaningless. However, there is one law that never changes: the chaos can never produce regular permanent sequences (the chaos remains the chaos). This can be used to catch movements of different size receiving a small profit.

The EA is based on three components:

1 — Good entry. I went through more than a dozen trade tactics to find the one to have at least 8 successful entries against 2 unsuccessful ones.

2 — Hold a position until a planned profit is received.

3 — Positive exit by profit and leading 2 statistical loss-making trades to zero. The EA also features Plus parameter adding several points of profit above zero.

**1 - Good entry**

We often come across financial news stating that the price increased by 2%, 1% etc. I have thoroughly studied the statistics on the market overbought/oversold trading tactics. We have the day's High and Low and the currency price of 1.23000. In order to enter a trade, the EA needs rise or fall set by Percent parameter. By default, the parameter is set to 1.3 which means the EA is to sell when reaching 1.2423.

Thus, we have the following parameters: day's Low 1.23000, current price 1.25000, sell threshold — Percent 1.3 %. The equation looks as follows: (((current price 1.25000\*100 )/Day's Low 1.23000)-100)>=Percent 1.3 %

The buy signal has the opposite equation. Thus, we take a roll-back from the strong movement.

[![](https://c.mql5.com/18/279/ScreenShotw16_small__2.jpg)](https://c.mql5.com/18/279/ScreenShotw16__2.jpg "https://c.mql5.com/18/55/ScreenShotw16__1.jpg")

Most of other tactics do not fall within the 8/2 ratio.

**2 - Hold a position until a planned profit is received.**

If the price moves in favorable direction after opening the first order, the EA waits for a take profit to trigger. If a lot is calculated from the deposit (Lots = 0, while Percent => 1), the lot of each new trade exceeds the previous one in case of a positive result. In order to calculate a lot as a percentage from free funds, we used the code from the [MQL4 Book](https://book.mql4.com/en "https://book.mql4.com/en"). The code was changed to allow setting a decimal value of the percentage (1.1% 1.8% 35.69%)

**3 - Positive exit by profit and leading 2 statistical loss-making trades to zero**

The averaging method (adding the same position with the same volume to the current one) is used to exit a losing trade. In other words, if the price moves against a position, the EA opens a new trade of the same type expecting the price to roll-back to the level where the result is 0. Without a martingale, the EA needs a roll-back of 50-52% to reach a zero level depending on spread and commission.

The chart with a fixed trading volume:

[![](https://c.mql5.com/18/279/TesterGraph_2_small__2.gif)](https://c.mql5.com/18/279/TesterGraph_2__2.gif "https://c.mql5.com/18/55/TesterGraph_2__1.gif")

With a martingale, the EA only needs a 20-22% roll-back to close an order series (averaging with martingale — adding the same position with an increased volume to the current one). This method is considered high-risk since you need a considerable amount of funds on your deposit in case the price moves 300-400 points.

Chart with martingale (the volumes vary depending on the number of open positions).

[![](https://c.mql5.com/18/279/TesterGraph2_small__2.gif)](https://c.mql5.com/18/279/TesterGraph2__2.gif "https://c.mql5.com/18/55/TesterGraph2__1.gif")

The Distanciya parameter is used for averaging when setting an opening of the next additional order, while the ShagDist parameter is used to increase the distance by the specified number of points per each new order.

The EA features the parameter for changing the averaging method:

> Standard Martin=False
>
> Using martingale Martin=True

Slip=2 (slippage in points)

Magic=1 (EA magic number).

Thus, we have the following chart when optimizing by Open prices

[![](https://c.mql5.com/18/279/TesterGraph_small__2.gif)](https://c.mql5.com/18/279/TesterGraph__2.gif "https://c.mql5.com/18/55/TesterGraph__1.gif")

Below are the test results in "Every tick" mode on EURUSD M30 from 2016.01.01 to 2016.11.12:

**![VR---SETKA---3 tester](https://c.mql5.com/18/279/VR---SETKA---3_tester__1.png "VR---SETKA---3 tester")**
