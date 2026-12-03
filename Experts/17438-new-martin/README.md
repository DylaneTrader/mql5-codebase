# New Martin

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-03-02T11:57Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17438
- **Fichiers** : `New_Martin.mq5`

> The New Martin Expert Advisor opens two opposite positions upon start. OnTradeTransaction handling. When Take Profit triggers, it opens a position (one position) in the same direction. The intersection of two MA indicators is a signal to open a position of a larger lot.

## Description

The Expert Advisor only works on accounts with hedging! (Read here about the hedging option: [MetaTrader 5 now features hedging option](/en/forum/81775))

Inspired by  "[Martin damped](/ru/forum/167026/)" (in Russian).

The **New Martin** Expert Advisor opens two opposite positions upon start. [OnTradeTransaction](/en/docs/basis/function/events#ontradetransaction) handling. When Take Profit triggers, it opens a position (one position) in the same direction. The intersection of two MA indicators is a signal to open a position of a larger lot.

Open two opposite positions at start

Then wait for the activation of TakeProfit (processing of trading transactions in [OnTradeTransaction](/en/docs/basis/function/events#ontradetransaction)):

* If a BUY position was closed, open (no only one) BUY position
* If a Sell position was closed, open (no only one) Sell position

![New Martin algorithm](https://c.mql5.com/18/280/New_Martin_algorithm__1.png "New Martin algorithm")

Then we have a losing position

How to eliminate it: waiting for the intersection of two MAs.

![New Martin crossing](https://c.mql5.com/18/280/New_Martin_crossing__1.png "New Martin crossing")

And open a position with an increased lot in the direction of the losing position.

The balance increases while equity does not grow

The method used: "Loss percent" (difference between equity and balance) is configured in the EA's inputs. It is calculated as follows:

![New Martin formula](https://c.mql5.com/18/280/New_Martin_formula__1.png "New Martin formula")
