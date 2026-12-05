# Tandem

- **Catégorie** : Experts
- **Auteur** : [Evgeniy Trofimov](https://www.mql5.com/en/users/evgetrofi)
- **Publié** : 2012-09-19T15:00Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/955
- **Fichiers** : `mymql_v2k1.mqh`, `printlog.mqh`, `tandem.mq5`

> Pair trading. Hedging. Market-neutral strategies.

## Description

If you are not familiar with pair trading, you can find information in the Literature section. The idea can be briefly described as follows:

If we compare the charts of two similar assets by putting them on one another, we will see that they diverge at a certain distance and then converge again. This happens again and again. Why shouldn't we use that to make money?

![](https://c.mql5.com/18/188/tandem_trade__1.png)

The Expert Advisor is set on EURUSD H1. GBPUSD is selected as the default correlating pair (Symbol2  variable or "Indirect symbol"). The Expert Advisor tracks the market following that plan but do not confuse it with synthetics! [Synthetic analysis](/en/articles/1472) is based on constant averaging and dragging both assets in. In this case, the charts are simply overlayed. But before overlaying, my Expert Advisor defines unrestricted starting point. Starting from there, it is assumed that two pairs have crossed for the first time. Then we scale Symbol2 so that its price fluctuations range was roughly similar to the range of the symbol, at which the Expert Advisor is installed. Some statistics is gathered for Range ("Field of training") candles. Maximum symbol divergences for this period are found. Further on, if the divergence by CorrectLimit ("Correction of signal border") from the maximum one occurs, a new position is opened. Or, if more precisely, pair of positions is opened (one position for each symbol). If symbols continue diverging, the second pair of deals is opened after the same number of points. The maximum number of such deals is limited by MaxDeals variable ("Maximum number of transactions").

CorrectDist variable ("Coefficient length of the search of separation") changes the value of the training period for deeper analysis.

The Expert Advisor trades on two currency pairs with both direct and reverse correlation. Correlation switch ("The correlation coefficient") is used for that. However, you can also trade on one pair analyzing divergences of two pairs. For example, you can trade on EURGBP instead of trading on two pairs EURUSD and GBPUSD. To do this, enter "EURGBP" without the quotes into Cross variable ("Which pair to trade instead of two (cross)"). If you are going to trade on GBPEUR, specify false value to the Expert Advisor in CrossType ("Direct cross-rate") variable.

After the expiration date of the knowledge obtained during the last training, retraining is performed via Optimum ("Interval of retraining") candles.

The Expert Advisor has 2 signals for closing all deals. If the symbols are moving back by CloseCorr ("Close on reducing of discrepancies") from the maximum divergence and when reaching Profit % in open positions.

mqh include files contain auxiliary functions for the Expert Advisor correct operation.  
 MyMQL\_v2.1.mqh - functions for adaptation of the Expert Advisor from MQL4 programming language to MQL5;  
 PrintLog.mqh - necessary for creating equity.csv table in Files folder when testing the Expert Advisor. The table contains the history of account equity changes. This information can be used for a detailed analysis of drawdowns during the tests. Also, equity changes' graphs of various trading systems can be overlayed.

### Test with default parameters for 11 years by open prices on EURUSD H1:

![](https://c.mql5.com/18/188/test1408__3.png)

**Literature:**

1. [https://en.wikipedia.org/wiki/Pairs\_trade](https://en.wikipedia.org/wiki/Pairs_trade "https://en.wikipedia.org/wiki/Pairs_trade")
2. [http://mts-trader.ru/2011/05/30/parnyiy-treyding/ (in Russian)](http://mts-trader.ru/2011/05/30/parnyiy-treyding/ "http://mts-trader.ru/2011/05/30/parnyiy-treyding/")
3. [http://forexsystems.ru/ruchnye-torgovye-strategii-i-taktiki/65087-parnyi-treiding-graal%60-est%60.html (in Russian)](https://forexsystemsru.com/ruchnye-torgovye-strategii-i-sistemy/65087-parnyi-treiding-graal%60-est%60.html "http://forexsystems.ru/ruchnye-torgovye-strategii-i-taktiki/65087-parnyi-treiding-graal`-est`.html")
4. The magazine attached in strategii\_parnogo\_treydinga.zip archive (in Russian)

**History of Changes:**

September 8, 2012 - improved the Expert Advisor code considering comments on possible "holes" in an indirect symbol's history.
