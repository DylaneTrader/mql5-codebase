# Get M1 OHLC data for MetaTrader 4 backtesting

- **Catégorie** : Experts
- **Auteur** : [Ziheng Zhuang](https://www.mql5.com/en/users/fxmeter)
- **Publié** : 2018-02-14T08:12Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20002
- **Fichiers** : `GetM1Data_v2.mq5`

> Usually most brokers do not provide M1 data over 3 months in MetaTrader 4, but they provide M1 data over 3 years in MT5. So we can use this tool to obtain the M1 data in MetaTrader 5 tester and save the data into .hst file for MetaTrader 4 backtesting.

## Description

Usually most brokers do not provide M1 data over 3 months in MetaTrader 4, but they provide M1 data over 3 years in MetaTrader 5. So we can use this tool to obtain the M1 data in MetaTrader 5 tester and save the data into .hst file for MetaTrader 4 backtesting.

### How to use it?

* Test EA in MetaTrader 5, select M1 time frame and 1 minute OHLC.
* After testing finish, the .hst file is saved in tester folder, copy it to your MetaTrader 4 history folder.
* Use period converter script to convert M1 .hst to other timeframes. [https://www.mql5.com/en/code/19839](/en/code/19839 "Period Converter All Timeframes - script for MetaTrader 4").

![EA Setting](https://c.mql5.com/18/283/2018-01-04_164001__1.png "EA Setting")
