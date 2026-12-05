# Multicurrency OnTickMarketWatch tick event handler

- **Catégorie** : Experts
- **Auteur** : [Konstantin Gruzdev](https://www.mql5.com/en/users/lizar)
- **Publié** : 2010-11-01T10:45Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/209
- **Fichiers** : `exontickmarketwatch.mq5`, `scontickmarketwatch.mq5`

> The OnTick event handler is designed to proceed the ticks for a certain symbol. This is the version of Multicurrency tick event handler.

## Description

The standard [OnTick()](/en/docs/basis/function/events#ontick) handler allows to receive the ticks for only one symbol. For multicurrency experts you need the ticks for several symbols.  In some cases it's necessary to recieve the ticks for all symbols from"Market Watch" window.

The Expert Advisor **exOnTickMarketWatch.mq5** uses the standard custom event handler of [OnChartEvent()](/en/docs/basis/function/events#onchartevent) function, it provides the following information:

1. Symbol index of the "Market Watch" window
2. Symbol name
3. Tick Bid price.
4. Symbol spread.

Launch the scOnTickMarketWatch.mq5 script to receive the ticks from "Market Watch" window.

**Recommendations:**

* This version of multicurrency event handler uses a lot of resources. The CPU usage can be decreased by increasing the delay variable of the script, but you can skip some ticks.
* After launch of the script and Expert Advisor you can specify the symbols by adding them in "Market Watch" window.
* You can modify the code for your needs, for example, you can configure it to receive the Ask price instead of spread.

P.S. It has been published at Russian [forum](/ru/forum/2455/page1/#comment_31624).

![Multicurrency OnTickMarketWatch() tick event handler](https://c.mql5.com/18/255/OnTickMarketWatch_en__1.jpg "Multicurrency OnTickMarketWatch() tick event handler")
