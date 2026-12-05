# Quotes Monitoring  (memory-mapped file)

- **Catégorie** : Experts
- **Auteur** : [---](https://www.mql5.com/en/users/sergeev)
- **Publié** : 2012-01-13T13:34Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/817
- **Fichiers** : `monitor_v2.mq5`

> This Expert Advisor is example of use of the Memory Mapping DLL for working with File Mapping functions. In this example the Expert Advisor create a virtual (memory-mapped) file and start to update the quotes on symbol. Using this way, Expert Advisors can exchange data (for example, quotes) using common memory-mapped file.

## Description

This Expert Advisor is example of use of the **[Memory Mapping](/en/code/816)** DLL for working with File Mapping functions.

In this example the Expert Advisor create a virtual (memory-mapped) file and start to update the quotes on symbol.

Using this way, Expert Advisors can exchange data (for example, quotes) using common memory-mapped file.

The format of the memory-mapped file is the same as used in [MetaTrader 4 Expert Advisor](/ru/code/10571). It means that you can exchange quotes between [МetaТrader 5](https://www.metatrader5.com/ "https://www.metatrader5.com/") and [МetaТrader 4](https://www.metatrader4.com/ "https://www.metatrader4.com/").

![Quotes Monitoring  (memory-mapped file)](https://c.mql5.com/18/257/11__1.gif "Quotes Monitoring  (memory-mapped file)")

The other data exchange can be organized using the similar way.

The code has a lot of comments and logs.

The MemMap32/64.dll library (see MemMap32/64.zip) must be placed to : terminal\_data\_folder\MQL5\Libraries
