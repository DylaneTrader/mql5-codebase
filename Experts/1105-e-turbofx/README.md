# e-TurboFx

- **Catégorie** : Experts
- **Auteur** : [Dmitry Fedoseev](https://www.mql5.com/en/users/integer)
- **Publié** : 2012-11-30T11:15Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1105
- **Fichiers** : `e-turbofx.mq5`

> The Expert Advisor tries "to catch" rollbacks after a strong movement. Candlestick analyses is used

## Description

The Expert Advisor is rewritten from MQL4, the author is [RickD](https://www.mql5.com/en/users/RickD "https://www.mql5.com/en/users/RickD"), link to the source - [https://www.mql5.com/en/code/7262](https://www.mql5.com/en/code/7262 "https://www.mql5.com/en/code/7262").

**How it works**

The Expert Advisor "catches" rollbacks after a strong movement. If we observe one direction N bars with the increasing size of body, the position will be opened in the back direction.

The image displays the work of the Expert Advisor in the strategy tester's visual mode.

![](https://c.mql5.com/18/186/1__19.png)

**Parameters**

* N - Number of bars of one direction with the increasing size of body.
* Lots - lot; when 0, the MaxrR parameter is used.
* StopLoss - Stop Loss in points, 0 - without Stop Loss.
* TakeProfit - Take Profit in point, 0 - without Take Profit.
