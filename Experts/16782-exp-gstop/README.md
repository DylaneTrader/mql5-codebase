# Exp_GStop

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:57Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16782
- **Fichiers** : `Exp_GStop.mq5`

> This Expert Advisor closes all positions if the total loss/profit exceeds a predefined limit.

## Description

This Expert Advisor closes all positions if the total loss/profit exceeds a predefined limit. In fact, this is a global stop loss and take profit for all positions simultaneously. The EA leaves appropriate comments on its actions in the log file.

//+----------------------------------------------+  
 //| Enumeration for loss calculation options     |  
 //+----------------------------------------------+  
 enum StopMode  
 {  
 ENUM\_PERCENT, //losses in percentage  
 ENUM\_CARRENCY //losses in deposit currency  
 };  
 //+----------------------------------------------+  
 //| Input parameters of the EA indicator         |  
 //+----------------------------------------------+  
 input StopMode LMode=ENUM\_PERCENT; //loss calculation method  
 input double StopLoss=20.0; //stop loss  
 input double TakeProfit=100.0; //take profit
