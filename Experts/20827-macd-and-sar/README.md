# MACD and SAR

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-18T10:52Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20827
- **Fichiers** : `MACD_and_SAR.mq5`

> A trading system based on indicators MACD and SAR. The signal receiving formula is completely optimizable.

## Description

**Idea by**: [Gatis](/en/users/gatgen "Gatis (gatgen)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA analyzes **four parameters**:

1. Value of the main line of **MACD on bar #1** (*macd\_main\_1*)
2. Value of the signal line of **MACD on bar #1** (*macd\_signal\_1*)
3. Value of indicator **SAR on bar #1** (*sar\_1*) relative to price **Bid** (*m\_symbol.Bid()*)

These parameters are combined in the basic formula of signals for Buy and Sell:

```
bool open_buy        = (macd_main_1>macd_signal_1 && macd_signal_1<0 && sar_1<m_symbol.Bid());
   bool open_sell       = (macd_main_1<macd_signal_1 && macd_signal_1>0 && sar_1>m_symbol.Bid());
```

However, you can optimize the values of signs **<** and **>** in any part of the formula. To do so, for each of signs **<** and **>**, their own variables (*InpMoreLessBuy\_1*, *InpMoreLessBuy\_2*, *InpMoreLessBuy\_3*, *InpMoreLessSell\_1*, *InpMoreLessSell\_2*, and *InpMoreLessSell\_3*) are introduced. With these variables, the basic formula is modified as follows:

```
bool open_buy=    (InpMoreLessBuy_1   ? macd_main_1>macd_signal_1      : macd_main_1<macd_signal_1) && 
                  (!InpMoreLessBuy_2  ? macd_signal_1 < 0              : macd_signal_1 > 0 ) &&
                  (!InpMoreLessBuy_3  ? sar_1         < m_symbol.Bid() : sar_1         > m_symbol.Bid() );
   bool open_sell=(!InpMoreLessSell_1 ? macd_main_1<macd_signal_1      : macd_main_1>macd_signal_1) && 
                  (InpMoreLessSell_2  ? macd_signal_1 > 0              : macd_signal_1 < 0 ) &&
                  (InpMoreLessSell_3  ? sar_1         > m_symbol.Bid() : sar_1         < m_symbol.Bid() );
```

The EA itself only operates when a new bar appears. When a signal is received, positions opposite to the signal received will be closed.

When optimizing the formula, it would also be reasonable to optimize the number of positions:

![MACD and SAR optimization](https://c.mql5.com/18/194/MACD_and_SAR_optimization__2.png "MACD and SAR optimization")
