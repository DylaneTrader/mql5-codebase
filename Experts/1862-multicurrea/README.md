# MultiCurrEA

- **Catégorie** : Experts
- **Auteur** : [Maxim Khrolenko](https://www.mql5.com/en/users/paladin800)
- **Publié** : 2013-10-30T11:23Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1862
- **Fichiers** : `multicurrea.mq5`

> An example of how to create a multicurrency Expert Advisor that trades using the Bollinger Bands indicator.

## Description

An example of a multicurrency Expert Advisor that uses the loop, where each iteration is responsible for trading each symbol separately.

In order not to depend on ticks of any of the symbols, the [OnTimer](/en/docs/basis/function/events#ontimer) function is used for event generation.

Values of [Bollinger Bands](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/bb "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/bb") are used for trading.

The EA trades according to the following strategy:

* Buy: the Ask price touches the bottom line of the Bollinger Bands calculated based on the low price.  
  Close: the Bid price touches the bottom line of the Bollinger Bands, calculated based on the high price.
* Sell: the Bid price touches the upper line of the Bollinger Bands, calculated based on the high price.  
  Close: the Ask price touches the upper line of the Bollinger Bands calculated based on the low price.
* Restrictions: only one deal can be conducted on one bar.

The presented code is only an example of how to create a multicurrency Expert Advisor. All the details of the program operation are described in the code.
