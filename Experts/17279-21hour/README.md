# 21hour

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T09:56Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17279
- **Fichiers** : `21hour.mq5`

> The Expert Advisor places two pending orders at a certain time.

## Description

The Expert Advisor places two pending orders at a certain time.

**Author of the idea** — [Maksim Zerkalov](/en/users/zerkmax1 "Maksim Zerkalov (zerkmax1)"), **author of the mq5 code** — [barabashkakvn](/en/users/barabashkakvn).   

Two orders are placed at the specified time. When on eof them triggers, the second one should be deleted. Exit either by Take Profit or after a specified time interval, depending on what happens earlier.

Added on 15.01.2017.

Version "1.01" - now two time intervals are available.

Test on EURUSD, M5 from 2016.06.26 to 2016.12.26:

![21hour tester v1.01](https://c.mql5.com/18/193/21hour_tester_v1_01__1.png "21hour tester v1.01")
