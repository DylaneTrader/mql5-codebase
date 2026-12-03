# E-Skoch-Open

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T12:11Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17475
- **Fichiers** : `E-Skoch-Open.mq5`

> Opens a SELL position on each bar, if Close of the 1st bar > Close of the 3rd bar. Opens a BUY position on each bar, if Close of the 3rd bar > Close of the 1st bar.

## Description

**Author of the idea** — [Skoch](/en/users/skoch "Skoch (Skoch)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn). 

Opens a SELL position on each bar, if Close of the 1st bar > Close of the 3rd bar. Opens a BUY position on each bar, if Close of the 3rd bar > Close of the 1st bar.

If you want to change the order opening condition, it can be easily done by changing the condition in just one line:

//--- BUY  
   if((iClose(3)>iClose(2)) && (iClose(1)<iClose(2)))  
.  
.  
.  
//--- SELL  
   if((iClose(3)>iClose(2)) && (iClose(2)<iClose(1)))
