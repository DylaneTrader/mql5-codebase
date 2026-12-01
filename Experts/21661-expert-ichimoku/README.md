# Expert Ichimoku

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-09-27T15:03Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21661
- **Fichiers** : `Expert_Ichimoku.mq5`

> An Expert Advisor based on the iIchimoku (Ichimoku Kinko Hyo) indicator.

## Description

**Idea by**: [Alina](/en/users/alinka "Alinka")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor is based on the iIchimoku (Ichimoku Kinko Hyo) indicator. If the last position was closed at a loss, the next one will be opened with the increased volume (the volume increase is one-time, there is no constant volume increase).

A losing position is tracked in OnTradeTransaction: transaction type [Structure of a trade transaction](/en/docs/constants/structures/mqltradetransaction "MQL5 Reference → Constants, Enumerations and Structures → Data Structures → Trade structure") and deal type [DEAL\_ENTRY\_OUT](/en/docs/constants/tradingconstants/dealproperties#enum_deal_entry "MQL5 Reference → Constants, Enumerations and Structures → Trading Constants → Deal properties → ENUM_DEAL_ENTRY") are expected.

### Input Parameters

Input Parameters

* Ichimoku: period of Tenkan-sen;
* Ichimoku: period of Kijun-sen;
* Ichimoku: period of Senkou Span B.

Trading parameters

* **Stop Loss** - stop loss;
* **Take Profit** - take profit;
* **Trailing Stop** - trailing;
* **Trailing Step** - trailing step;
* **Maximum positions** - maximum number of positions in the market;
* **Lots** - fixed position volume;
* **Risk** - position volume calculated dynamically as risk percent per trade;
* **magic number** - unique EA identifier.

EURUSD, H1:

![Expert Ichimoku](https://c.mql5.com/18/286/Expert_Ichimoku__1.png "Expert Ichimoku")
