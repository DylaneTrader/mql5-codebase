# EES Hedger

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-07-09T10:29Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18494
- **Fichiers** : `EES_Hedger.mq5`

> This utility tracks positions opened manually or by another EA for the current symbol and opens an opposite position. Opening the positions is tracked in OnTradeTransaction.

## Description

**Idea by**: [eesfx](/en/users/eesfx "eesfx (eesfx)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

You need trading in the opposite trend? When trading manually or using another EA, utility EES Hedger can instantly open opposite positions in a manner specified in its parameters. Moments of opening manually or by another EA are tracked in [OnTradeTransaction](/en/docs/basis/function/events#ontradetransaction "MQL5 Reference → Language Basics → Functions → Event Handling Functions → OnTradeTransaction").

### Instructions

For instance, you use SAR to trade on GBPUSD, and SAR uses magic number 1234. Now you want to use EES Hedger together with SAR. Open another GBPUSD chart, i.e., use the same currency pair as that, on which SAR is trading. Here, it is important that the timeframe is the same as or lower than that used by SAR.

Now, in the external variables of EES Hedger: Specify the SAR magic number in Original\_EA\_Magic; in our case, it is 1234. Then make sure that Advocate\_EA\_Magic differs from Original\_EA\_Magic. As soon as SAR opens a transaction, EES Hedger will open an opposite one. If you want to use EES Hedger for manual trading, just set Original\_EA\_Magic = 0.

### Program Parameters

* **Lots** - volume of position to be opened by "EES Hedger";
* **Stop loss, per trade (in pips)** - stop loss of position to be opened by "EES Hedger";
* **Take profit amount, per trade (in pips)** - take profit of position to be opened by "EES Hedger";
* **Trailing Stop (in pips)** - trailing of position opened by "EES Hedger";
* **Trailing Step (in pips)** - the trailing step of position opened by "EES Hedger";
* **This is the magic number that your 1st EA uses where advocate EA will base its trades on** - the magic number used by the first EA, on which the advocating EA will ground its trades;
* **This is the advocate EAs own magic number please keep it unique to avoid conflict** - the advocating EA's own magic number; please maintain its uniqueness to avoid collisions.
