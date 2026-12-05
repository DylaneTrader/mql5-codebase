# An Expert Advisor - Index Moving Average

- **Catégorie** : Experts
- **Auteur** : [Vladimir Mikhailov](https://www.mql5.com/en/users/mvv444)
- **Publié** : 2010-07-30T18:16Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/149
- **Fichiers** : `ima_expert.mq5`, `ima.mq5`

> This Expert Advisor uses the Index Moving Average indicator.

## Description

This Expert Advisor implements the trading strategy, based on the [Index Moving Average (IMA)](/en/code/146) indicator, its money management system dependent on the specified risk and loss size.

**The strategy**

The daily bars are used for trading. The signals checks when the new bar is appear.

The formulae is:

k=(ima0 – ima1)/|ima1|

where ima0 – the current value of IMA indicator, ima1 – is the previous value of the IMA indicator.

* Open long position, when k>= 0,5;
* Open short position, when k<= -0,5.

The management of opened position is based on the trailing stop, specified in the value of the **take** parameter.  
The loss trade is closed, according the specified **drop** parameter.

The lot size is changed with the minimal step up to the value, specified in **max\_lots** parameter.

If this value is equal to 0, the lot can be from the minimal up the maximal allowed for the symbol.

![An Expert Advisor - Index Moving Average](https://c.mql5.com/18/255/001__1.png "An Expert Advisor - Index Moving Average")

![An Expert Advisor - Index Moving Average](https://c.mql5.com/18/255/002__1.png "An Expert Advisor - Index Moving Average")
