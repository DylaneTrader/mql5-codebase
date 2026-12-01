# FORTS Currency Powers

- **Catégorie** : Experts
- **Auteur** : [Quantum](https://www.mql5.com/en/users/quantum)
- **Publié** : 2018-01-22T10:01Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19545
- **Fichiers** : `FORTS_Currency_Power.mq5`, `CurrencyPowerIndex.mqh`

> An example of creating synthetic instruments for calculating the strength of RTS, USD, RUB based on futures contracts of the FORTS market.

## Description

### Description:

[FOREX Currency Powers](/en/code/19544) provides an example of calculation of Forex currency strengths using synthetic financial instruments.

Similarly, we can calculate the strengths of RTS, USD and RUB of the FORTS futures market.

Using the values of futures contracts "MIX-3.18" (~RTSRUB), "RTS-3.18" (~RTSUSD),  "Si-3.18" (~USDRUB), "Eu-3.18" (~EURRUB), we can create an indicator of currency strengths:

<FORTS.RTS> = (RTSUSD+RTSRUB)/2  
<FORTS.USD> = (USDRTS+USDRUB)/2  
<FORTS.RUB> = (RUBRTS+RUBUSD+RUBEUR)/3

Copy the CurrencyPowerIndex.mqh file to <terminal\_data\_folder>\MQL5\Include.

After you launch FORTS\_Currency\_Power.mq5, the following synthetic instruments will appear in the Market Watch window: FORTS.RTS.M5, FORTS.USD.M5, FORTS.RUB.M5:

![Fig.1. Synthetic symbols FORTS.RTS.M5, FORTS.USD.M5, FORTS.RUB.M5](https://c.mql5.com/18/193/MarketWatch2__1.png "Fig.1. Synthetic symbols FORTS.RTS.M5, FORTS.USD.M5, FORTS.RUB.M5")

Fig.1. Synthetic symbols FORTS.RTS.M5, FORTS.USD.M5, FORTS.RUB.M5

![Fig. 2. Tick charts of the synthetic instrument FORTS.RTS.M5](https://c.mql5.com/18/193/FORTS_RTS_Ticks__1.png "Fig. 2. Tick charts of the synthetic instrument FORTS.RTS.M5")

Fig. 2. A tick chart of the synthetic instrument FORTS.RTS.M5

![Fig. 3. A tick chart of the synthetic instrument FORTS.USD.M5](https://c.mql5.com/18/193/FORTS_USD_Ticks__1.png "Fig. 3. A tick chart of the synthetic instrument FORTS.USD.M5")

Fig. 3. A tick chart of the synthetic instrument FORTS.USD.M5

![Fig. 4. A tick chart of the synthetic instrument FORTS.RUB.M5](https://c.mql5.com/18/193/FORTS_RUB_Ticks__1.png "Fig. 4. A tick chart of the synthetic instrument FORTS.RUB.M5")

Fig. 4. A tick chart of the synthetic instrument FORTS.RUB.M5

![Fig. 5. Strength of RTS, USD, RUB calculated based on FORTS futures contracts](https://c.mql5.com/18/193/FORTS_Currency_Powers__4.png "Fig. 5. Strength of RTS, USD, RUB calculated based on FORTS futures contracts")

Fig. 5. Strength of RTS, USD, RUB calculated based on FORTS futures contracts
