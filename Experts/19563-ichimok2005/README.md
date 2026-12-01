# ichimok2005

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T10:02Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19563
- **Fichiers** : `ichimok2005.mq5`

> An Expert Advisor based on the iIchimoku (Ichimoku Kinko Hyo) indicator. Fixed lot.

## Description

**The author of the idea**: [John Smith](/en/users/scriptor "John Smith (Scriptor)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The EA trades based on the signals of [iIchimoku](/en/docs/indicators/iichimoku "MQL5 Reference → Technical Indicators → iIchimoku") (Ichimoku Kinko Hyo) using a fixed lot. When a signal emerges, opposite positions are closed.

The Buy signal:

```
   if(Senkou_Span_A>Senkou_Span_B)
      if(Close>Open)
         if(Senkou_Span_B<Close && Close<Senkou_Span_A)
```

Example:

![ichimok2005 Open Buy](https://c.mql5.com/18/282/ichimok2005_Open_Buy__1.png "ichimok2005 Open Buy")

The Sell signal:

```
   if(Senkou_Span_B>Senkou_Span_A)
      if(Open>Close)
         if(Senkou_Span_B>Close && Close>Senkou_Span_A)
```

### Input Parameters

* Ichimoku settings
  + **Ichimoku: period of Tenkan-sen**;
  + **Ichimoku: period of Kijun-sen**;
  + **Ichimoku: period of Senkou Span B**.
* Trade settings
  + **Lots** - position volume;
  + **Stop Loss** (in pips) - stop loss value;
  + **Take Profit** (in pips) - take profit value;
  + **magic number** - Expert Advisor identifier.

Example of EA launch on EURUSD,H3:

![ichimok2005 EURUSD H3](https://c.mql5.com/18/282/ichimok2005_EURUSD_H3__1.png "ichimok2005 EURUSD H3")
